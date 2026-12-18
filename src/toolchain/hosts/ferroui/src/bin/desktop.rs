//! [FLUTTER-RENDERER-HOST] Native macOS `FerroUI` `ProGPU` windowed host for Dart-flavor Flutter apps.
//! Uses `FerroUI.Native` for `AppKit` windowing and `FerroUI.ProGPU.Rust` (Metal via wgpu 31, zero Skia).

#[cfg(not(target_os = "macos"))]
fn main() -> std::process::ExitCode {
    eprintln!("desktop host only runs on macOS");
    std::process::ExitCode::FAILURE
}

#[cfg(target_os = "macos")]
fn main() -> std::process::ExitCode {
    macos::run()
}

#[cfg(target_os = "macos")]
mod macos {
    use ferroui_base::input::raw::{RawPointerEventArgs, RawPointerEventType};
    use ferroui_base::input::{FocusManager, IInputRoot, InputElement};
    use ferroui_base::media::immutable::ImmutableSolidColorBrush;
    use ferroui_base::media::{Color, IBrush};
    use ferroui_base::platform::{
        IDrawingContextImpl, IFontManagerImpl, IPlatformGraphics, IPlatformRenderInterface,
        IPlatformRenderInterfaceContext, IRenderTarget, ITextShaperImpl, RenderTargetSceneInfo,
    };
    use ferroui_base::rendering::composition::CompositionTransparencyLevel;
    use ferroui_base::threading::{CancellationToken, Dispatcher, DispatcherPriority, DispatcherTimer};
    use ferroui_base::{FerroLocator, LocatorExtensions, Matrix, PixelPoint, PixelSize, Point, Rect, Ref, Size};
    use ferroui_controls::platform::{IWindowImpl, IWindowingPlatform};
    use ferroui_controls::WindowResizeReason;
    use ferroui_native::{FerroNativePlatform, FerroNativePlatformOptions, FerroNativeRenderingMode};
    use osprey_flutter_ferroui::frame::{argb_u32, draw_oval, draw_rect, draw_shadow};
    use osprey_flutter_ferroui::text::{font_file, shape, Faces};
    use std::cell::{Cell, RefCell};
    use std::ffi::{c_char, CStr};
    use std::path::{Path, PathBuf};
    use std::process::ExitCode;
    use std::rc::Rc;
    use std::sync::Arc;
    use std::time::Duration;

    extern "C" {
        fn osprey_main() -> i32;
        fn osprey_flutter_ferroui_frame(w: f64, h: f64, tapped: bool, x: f64, y: f64) -> i64;
    }

    const APP_STAMP: &str = env!("OSPREY_FLUTTER_APP_STAMP");

    #[derive(Clone)]
    enum Op {
        Rect(Rect, f64, u32),
        Shadow(Rect, f64, f64, u32),
        Oval(Rect, u32),
        Text { text: String, file: &'static str, spacing: f64, origin: Point, size: f64, argb: u32 },
    }

    thread_local! {
        static RECORDED: RefCell<Option<Vec<Op>>> = const { RefCell::new(None) };
    }

    fn push_op(op: Op) -> i64 {
        RECORDED.with_borrow_mut(|slot| match slot.as_mut() {
            Some(list) => {
                list.push(op);
                1
            }
            None => -1,
        })
    }

    #[no_mangle]
    pub extern "C" fn flutter_host_rect(x: f64, y: f64, w: f64, h: f64, radius: f64, argb: i64) -> i64 {
        push_op(Op::Rect(Rect::new(x, y, w, h), radius, argb_u32(argb)))
    }

    #[no_mangle]
    pub extern "C" fn flutter_host_shadow(
        x: f64,
        y: f64,
        w: f64,
        h: f64,
        radius: f64,
        elevation: f64,
        argb: i64,
    ) -> i64 {
        push_op(Op::Shadow(Rect::new(x, y, w, h), radius, elevation, argb_u32(argb)))
    }

    #[no_mangle]
    pub extern "C" fn flutter_host_oval(x: f64, y: f64, w: f64, h: f64, argb: i64) -> i64 {
        push_op(Op::Oval(Rect::new(x, y, w, h), argb_u32(argb)))
    }

    #[no_mangle]
    pub unsafe extern "C" fn flutter_host_text(
        text: *const c_char,
        glyph: i64,
        family: *const c_char,
        weight: i64,
        spacing: f64,
        x: f64,
        baseline: f64,
        size: f64,
        argb: i64,
    ) -> i64 {
        // SAFETY: Osprey passes NUL-terminated strings that outlive this callback.
        let (Ok(text), Ok(family)) = (unsafe { CStr::from_ptr(text) }.to_str(), unsafe { CStr::from_ptr(family) }.to_str()) else {
            return -1;
        };
        let icon = u32::try_from(glyph).ok().filter(|&cp| cp != 0).and_then(char::from_u32).map(String::from);
        push_op(Op::Text {
            text: icon.unwrap_or_else(|| text.to_owned()),
            file: font_file(family, weight),
            spacing,
            origin: Point::new(x + spacing / 2.0, baseline),
            size,
            argb: argb_u32(argb),
        })
    }

    fn capture(width: f64, height: f64, tap: Option<Point>) -> Result<Vec<Op>, String> {
        RECORDED.set(Some(Vec::new()));
        let (tapped, x, y) = tap.map_or((false, 0.0, 0.0), |pt| (true, pt.x, pt.y));
        // SAFETY: single UI thread; Osprey exports `osprey_flutter_ferroui_frame`.
        let status = unsafe { osprey_flutter_ferroui_frame(width, height, tapped, x, y) };
        let ops = RECORDED.take().unwrap_or_default();
        if status < 0 { Err(format!("Osprey refused frame ({width}x{height})")) } else { Ok(ops) }
    }

    struct InputRoot {
        root: Ref<InputElement>,
        pointer_over: RefCell<Option<Ref<InputElement>>>,
        cursor: RefCell<Option<Ref<InputElement>>>,
    }

    impl IInputRoot for InputRoot {
        fn focus_manager(&self) -> Option<Rc<FocusManager>> { None }
        fn pointer_over_element(&self) -> Option<Ref<InputElement>> { self.pointer_over.borrow().clone() }
        fn set_pointer_over_element(&self, value: Option<Ref<InputElement>>) { drop(self.pointer_over.replace(value)); }
        fn cursor_element(&self) -> Option<Ref<InputElement>> { self.cursor.borrow().clone() }
        fn set_cursor_element(&self, value: Option<Ref<InputElement>>) { drop(self.cursor.replace(value)); }
        fn root_element(&self) -> Ref<InputElement> { self.root.clone() }
        fn focus_root(&self) -> Ref<InputElement> { self.root.clone() }
        fn pointer_over_invalidated(&self) {}
    }

    struct Painter {
        render: Rc<dyn IPlatformRenderInterface>,
        fonts: Rc<dyn IFontManagerImpl>,
        shaper: Rc<dyn ITextShaperImpl>,
        faces: Option<Faces>,
    }

    impl Painter {
        fn replay(&mut self, ctx: &mut dyn IDrawingContextImpl, ops: &[Op]) {
            ctx.clear(Color::from_uint32(0xffff_ffff));
            for op in ops {
                match op {
                    Op::Rect(bounds, radius, argb) => draw_rect(ctx, *bounds, *radius, *argb),
                    Op::Shadow(bounds, radius, elev, argb) => draw_shadow(ctx, *bounds, *radius, *elev, *argb),
                    Op::Oval(bounds, argb) => draw_oval(ctx, *bounds, *argb),
                    Op::Text { text, file, spacing, origin, size, argb } => {
                        let Some(face) = self.faces.as_mut().and_then(|f| f.face(&*self.fonts, file)) else { continue };
                        let glyphs = shape(&*self.shaper, &face, text, *size, *spacing);
                        let run = self.render.create_glyph_run(&face, *size, &glyphs, *origin);
                        let ink = ImmutableSolidColorBrush::new(Color::from_uint32(*argb));
                        ctx.draw_glyph_run(Some(&ink as &dyn IBrush), &*run);
                    }
                }
            }
        }
    }

    struct HostState {
        window: Rc<dyn IWindowImpl>,
        backend: Rc<dyn IPlatformRenderInterfaceContext>,
        render_target: RefCell<Option<Rc<dyn IRenderTarget>>>,
        painter: RefCell<Painter>,
        last_good: RefCell<Vec<Op>>,
        pending_tap: Cell<Option<Point>>,
        paints: Cell<u32>,
    }

    impl HostState {
        fn paint(&self) {
            let size = self.window.client_size();
            let scale = self.window.render_scaling();
            let pixels = PixelSize::from_size(size, scale);
            if pixels.width <= 0 || pixels.height <= 0 { return; }
            match capture(size.width, size.height, self.pending_tap.take()) {
                Ok(ops) => *self.last_good.borrow_mut() = ops,
                Err(reason) => eprintln!("refused frame (keeping last good): {reason}"),
            }
            let target = {
                let mut slot = self.render_target.borrow_mut();
                slot.get_or_insert_with(|| self.backend.create_render_target(&self.window.surfaces())).clone()
            };
            let info = RenderTargetSceneInfo::new(pixels, scale, CompositionTransparencyLevel::None);
            let (mut ctx, _) = target.create_drawing_context(&info);
            ctx.set_transform(Matrix::create_scale(scale, scale));
            self.painter.borrow_mut().replay(&mut *ctx, &self.last_good.borrow());
            ctx.dispose();
            self.paints.set(self.paints.get() + 1);
        }

        fn tap(&self, point: Point) {
            self.pending_tap.set(Some(point));
            self.paint();
        }
    }

    fn fab_center(ops: &[Op]) -> Option<Point> {
        ops.iter().find_map(|op| match op {
            Op::Rect(b, _, _) if (b.width - 56.0).abs() < 1.0 && (b.height - 56.0).abs() < 1.0 => {
                Some(Point::new(b.x + b.width / 2.0, b.y + b.height / 2.0))
            }
            _ => None,
        })
    }

    fn texts(ops: &[Op]) -> Vec<String> {
        ops.iter().filter_map(|op| match op { Op::Text { text, .. } => Some(text.clone()), _ => None }).collect()
    }

    fn parse_args(args: &[String]) -> (String, Option<PathBuf>) {
        let (mut title, mut fonts, mut idx) = ("Osprey Flutter (FerroUI ProGPU)".to_owned(), None, 1);
        while idx + 1 < args.len() {
            match args[idx].as_str() {
                "--title" => title.clone_from(&args[idx + 1]),
                "--fonts" => fonts = Some(Path::new(&args[idx + 1]).to_path_buf()),
                _ => {}
            }
            idx += 2;
        }
        (title, fonts)
    }

    fn wire_smoke(state: &Rc<HostState>, taps: u32, ok: &Rc<Cell<bool>>) {
        let initial = Rc::new(RefCell::new(Vec::<String>::new()));
        for step in 0..=taps {
            let (st, init, done) = (state.clone(), initial.clone(), ok.clone());
            let delay = Duration::from_millis(350 + u64::from(step) * 250);
            DispatcherTimer::run_once(
                move || {
                    let current = texts(&st.last_good.borrow());
                    if step == 0 {
                        (*init.borrow_mut()).clone_from(&current);
                        println!("smoke frame 0 ({} paints): {current:?}", st.paints.get());
                    } else {
                        println!("smoke after tap {step}: {current:?}");
                    }
                    if step < taps {
                        let center = fab_center(&st.last_good.borrow());
                        if let Some(pt) = center { st.tap(pt); }
                    } else {
                        done.set(*init.borrow() != current && st.paints.get() > 0);
                        st.window.dispose();
                    }
                },
                delay,
                DispatcherPriority::NORMAL,
            )
            .detach();
        }
    }

    pub fn run() -> ExitCode {
        let _ = APP_STAMP;
        // SAFETY: called once on the single host UI thread before any frame export.
        if unsafe { osprey_main() } != 0 {
            eprintln!("osprey_main returned non-zero");
            return ExitCode::FAILURE;
        }
        let args: Vec<String> = std::env::args().collect();
        let (title, font_dir) = parse_args(&args);
        let options = FerroNativePlatformOptions {
            rendering_mode: vec![FerroNativeRenderingMode::Metal, FerroNativeRenderingMode::Software],
            ..FerroNativePlatformOptions::default()
        };
        let platform = FerroNativePlatform::initialize(options);
        platform.setup_application_name_with(Some(&title));
        ferroui_progpu_rust::initialize();
        ferroui_progpu_rust::initialize_text_shaping();
        let locator = FerroLocator::current();
        let gfx = locator.get_service::<Arc<dyn IPlatformGraphics>>().map(|g| g.create_context());
        let render = locator.get_required_service::<dyn IPlatformRenderInterface>();
        let painter = Painter {
            render: render.clone(),
            fonts: locator.get_required_service::<dyn IFontManagerImpl>(),
            shaper: locator.get_required_service::<dyn ITextShaperImpl>(),
            faces: font_dir.as_deref().map(Faces::new),
        };
        let window = locator.get_required_service::<dyn IWindowingPlatform>().create_window();
        let state = Rc::new(HostState {
            window: window.clone(),
            backend: render.create_backend_context(gfx),
            render_target: RefCell::new(None),
            painter: RefCell::new(painter),
            last_good: RefCell::new(Vec::new()),
            pending_tap: Cell::new(None),
            paints: Cell::new(0),
        });
        let cancel = CancellationToken::new();
        window.set_input_root(Rc::new(InputRoot {
            root: InputElement::new(),
            pointer_over: RefCell::new(None),
            cursor: RefCell::new(None),
        }));
        let weak = Rc::downgrade(&state);
        window.set_paint(Some(Rc::new(move |_| { if let Some(st) = weak.upgrade() { st.paint(); } })));
        let weak = Rc::downgrade(&state);
        window.set_input(Some(Rc::new(move |e| {
            if let (Some(st), Some(ptr)) = (weak.upgrade(), e.downcast_ref::<RawPointerEventArgs>()) {
                if ptr.type_() == RawPointerEventType::LeftButtonUp { st.tap(ptr.position()); }
            }
        })));
        let (weak, stop) = (Rc::downgrade(&state), cancel.clone());
        window.set_closed(Some(Rc::new(move || {
            if let Some(st) = weak.upgrade() {
                if let Some(rt) = st.render_target.borrow_mut().take() { rt.dispose(); }
            }
            stop.cancel();
        })));
        window.set_title(Some(&title));
        window.resize(Size::new(393.0, 852.0), WindowResizeReason::Application);
        window.move_(PixelPoint::new(160, 120));
        window.show(true, false);

        let smoke_ok = Rc::new(Cell::new(true));
        if let Some(taps) = std::env::var("OSPREY_MACOS_SMOKE_TAPS").ok().and_then(|v| v.parse::<u32>().ok()) {
            smoke_ok.set(false);
            wire_smoke(&state, taps, &smoke_ok);
        }
        Dispatcher::ui_thread().main_loop(&cancel);
        if smoke_ok.get() { ExitCode::SUCCESS } else { ExitCode::FAILURE }
    }
}
