//! [FLUTTER-RENDERER-HOST] iOS `FerroUI` `ProGPU` host for Dart-flavor Flutter apps.
//!
//! `FerroUI.iOS` runs `UIKit` and `FerroUI.ProGPU.Rust` draws (Metal via wgpu, zero Skia). The app's single view is
//! one control that runs an Osprey frame on the UI thread and hands the shaped [`display::Frame`] to the render
//! thread. `OSPREY_IOS_SMOKE_TAPS=<n>` (`SIMCTL_CHILD_` from `simctl launch`) taps the FAB n times and reports.

#[cfg(not(target_os = "ios"))]
fn main() -> std::process::ExitCode {
    use std::io::Write;
    drop(writeln!(std::io::stderr().lock(), "ios host only runs on iOS"));
    std::process::ExitCode::FAILURE
}

#[cfg(target_os = "ios")]
#[path = "../display.rs"]
pub mod display;

#[cfg(target_os = "ios")]
fn main() {
    ferroui_ios::run_application_with(std::rc::Rc::new(ios::Delegate));
}

/// The application, its one view, and the view's draw operation.
#[cfg(target_os = "ios")]
pub mod ios {
    #![expect(unsafe_code, reason = "starts the linked Osprey app through its C ABI")]
    #![expect(clippy::float_arithmetic, reason = "the safe area offsets real-valued logical pixels")]

    use super::display::{capture, log, osprey_main, report, Frame, Op, Painter, APP_STAMP};
    use ferroui_base::input::{InputElementImpl, InputElementImplExt, PointerReleasedEventArgs};
    use ferroui_base::interactivity::InteractiveImpl;
    use ferroui_base::layout::LayoutableImpl;
    use ferroui_base::media::{DrawingContext, ImmediateDrawingContext};
    use ferroui_base::reactive::IDisposable;
    use ferroui_base::rendering::scene_graph::ICustomDrawOperation;
    use ferroui_base::threading::{DispatcherPriority, DispatcherTimer};
    use ferroui_base::{ferro_class, ferro_impl_classes, instantiate, FerroObjectImpl, Matrix, Point, Rect, Ref};
    use ferroui_base::{StyledElementImpl, VisualImpl};
    use ferroui_controls::platform::{IInsetsManager, SafeAreaChangedArgs};
    use ferroui_controls::{
        AppBuilder, Application, ApplicationImpl, ApplicationImplExt, Control, ControlImpl, NewApplication, TopLevel,
    };
    use ferroui_ios::{FerroApplicationDelegate, IFerroAppDelegate, IosApplicationExtensions};
    use ferroui_progpu_rust::ProGpuRustApplicationExtensions;
    use osprey_flutter_ferroui::frame::draw_rect;
    use std::cell::{Cell, RefCell};
    use std::path::Path;
    use std::rc::Rc;
    use std::sync::Arc;
    use std::time::Duration;

    /// Builds the app on `UIKit` with the `ProGPU` renderer.
    #[derive(Clone, Copy, Debug)]
    pub struct Delegate;

    impl FerroApplicationDelegate for Delegate {
        fn create_app_builder(&self, app_delegate: Rc<dyn IFerroAppDelegate>) -> AppBuilder {
            AppBuilder::configure::<App>().use_ios_with_delegate(app_delegate).use_progpu_rust()
        }
    }

    /// The application: starts the Osprey app and shows its view.
    #[repr(C)]
    struct App {
        /// The `FerroUI` application.
        base: Application,
    }

    ferro_class!(App: Application);
    ferro_impl_classes!(App: FerroObjectImpl);

    impl NewApplication for App {
        fn new_application() -> Ref<Self> {
            instantiate(Self { base: Application::construct() })
        }
    }

    impl ApplicationImpl for App {
        fn on_framework_initialization_completed(this: &Self) {
            // SAFETY: called once on the UI thread before any frame export.
            let status = unsafe { osprey_main() };
            let lifetime = this.application_lifetime();
            match lifetime.as_ref().and_then(|l| l.as_single_view_application_lifetime()) {
                Some(single_view) if status == 0 => {
                    let view = FlutterView::new();
                    let taps = std::env::var("OSPREY_IOS_SMOKE_TAPS").ok().and_then(|v| v.parse::<u32>().ok());
                    for step in taps.into_iter().flat_map(|last| 0..=last) {
                        FlutterView::schedule_smoke(Ref::clone(&view), step, taps);
                    }
                    single_view.set_main_view(Some(view.upcast()));
                }
                _ => log(&format!("osprey_main returned {status} or the app has no single view")),
            }
            Self::parent_on_framework_initialization_completed(this);
        }
    }

    /// The whole screen: each render runs one Osprey frame, with the tap that invalidated it.
    #[repr(C)]
    struct FlutterView {
        /// The `FerroUI` control.
        base: Control,
        /// Shapes text; made on the first render, once `ProGPU` is registered.
        painter: RefCell<Option<Painter>>,
        /// The last frame Osprey drew.
        last_good: RefCell<Arc<Frame>>,
        /// The tap the next frame handles, in view coordinates.
        pending_tap: Cell<Option<Point>>,
        /// The subscription to safe-area changes.
        insets_watch: RefCell<Option<Rc<dyn IDisposable>>>,
    }

    ferro_class!(FlutterView: Control);
    ferro_impl_classes!(FlutterView: FerroObjectImpl, StyledElementImpl, InteractiveImpl, ControlImpl);

    impl LayoutableImpl for FlutterView {}

    impl InputElementImpl for FlutterView {
        fn on_pointer_released(this: &Self, e: &PointerReleasedEventArgs) {
            Self::parent_on_pointer_released(this, e);
            this.pending_tap.set(Some(e.get_position(Some(this))));
            this.invalidate_visual();
        }
    }

    impl VisualImpl for FlutterView {
        fn render(this: &Self, context: &mut DrawingContext<'_>) {
            this.watch_insets();
            let (width, height, top) = (this.bounds().width, this.bounds().height, this.safe_top());
            let tap = this.pending_tap.take().map(|pt| Point::new(pt.x, pt.y - top));
            match capture(width, height - top, tap) {
                Ok(ops) => *this.last_good.borrow_mut() = Arc::new(this.shape(ops)),
                Err(reason) => log(&format!("refused frame (keeping last good): {reason}")),
            }
            let frame = Arc::clone(&this.last_good.borrow());
            let bounds = Rect::new(0.0, 0.0, width, height);
            let op: Arc<dyn ICustomDrawOperation> = Arc::new(FlutterOp { bounds, top, frame });
            context.custom(&op);
        }
    }

    impl FlutterView {
        /// A view with no frame yet.
        fn new() -> Ref<Self> {
            instantiate(Self {
                base: Control::construct(),
                painter: RefCell::new(None),
                last_good: RefCell::new(Arc::default()),
                pending_tap: Cell::new(None),
                insets_watch: RefCell::new(None),
            })
        }

        /// Smoke step `step`, 700 ms apart: reports the frame's texts, then taps the FAB unless it is the last step.
        fn schedule_smoke(view: Ref<Self>, step: u32, taps: Option<u32>) {
            let run = move || {
                let frame = Arc::clone(&view.last_good.borrow());
                report(&format!("smoke step {step} (app {APP_STAMP}): {:?}", frame.texts()));
                if let Some(pt) = frame.fab_center().filter(|_| Some(step) != taps) {
                    view.pending_tap.set(Some(Point::new(pt.x, pt.y + view.safe_top())));
                    view.invalidate_visual();
                }
            };
            let delay = Duration::from_millis(u64::from(step).saturating_mul(700).saturating_add(1500));
            drop(DispatcherTimer::run_once(run, delay, DispatcherPriority::NORMAL).detach());
        }

        /// The top level's insets manager, once the view is shown.
        fn insets(&self) -> Option<Rc<dyn IInsetsManager>> {
            TopLevel::get_top_level(Some(self))?.insets_manager()
        }

        /// The status bar's height: Flutter lays the app out below it.
        fn safe_top(&self) -> f64 {
            self.insets().map_or(0.0, |insets| insets.safe_area_padding().top)
        }

        /// Renders again when `UIKit` reports the safe area, which lands after the first frame.
        fn watch_insets(&self) {
            let mut slot = self.insets_watch.borrow_mut();
            if slot.is_some() {
                return;
            }
            let weak = self.to_ref().downgrade();
            let redraw = Rc::new(move |_: &SafeAreaChangedArgs| {
                if let Some(view) = weak.upgrade() {
                    view.invalidate_visual();
                }
            });
            *slot = self.insets().map(|insets| insets.safe_area_changed(redraw));
        }

        /// Shapes on the UI thread, whose locator holds `ProGPU`'s services; fonts sit beside the executable.
        fn shape(&self, ops: Vec<Op>) -> Frame {
            let mut slot = self.painter.borrow_mut();
            let painter = slot.get_or_insert_with(|| {
                let bundle = std::env::current_exe().ok().and_then(|exe| exe.parent().map(Path::to_path_buf));
                Painter::new(bundle.as_deref())
            });
            painter.frame(ops)
        }
    }

    /// One frame for the render thread, drawn below the status bar, whose strip takes the app bar's colour as
    /// Flutter's `AppBar` extends under it.
    struct FlutterOp {
        /// The view's bounds.
        bounds: Rect,
        /// The status bar's height.
        top: f64,
        /// The frame to draw.
        frame: Arc<Frame>,
    }

    impl ICustomDrawOperation for FlutterOp {
        fn bounds(&self) -> Rect { self.bounds }
        fn hit_test(&self, p: Point) -> bool { self.bounds.contains(p) }
        fn equals(&self, _other: &dyn ICustomDrawOperation) -> bool { false }
        fn dispose(&self) {}
        fn render(&self, context: &mut ImmediateDrawingContext<'_>) {
            let ctx = context.platform_impl();
            let base = ctx.transform();
            ctx.set_transform(base.prepend(Matrix::create_translation(0.0, self.top)));
            self.frame.replay(ctx);
            ctx.set_transform(base);
            let strip = Rect::new(0.0, 0.0, self.bounds.width, self.top);
            draw_rect(ctx, strip, 0.0, self.frame.top_colour(self.bounds.width).unwrap_or(0xffff_ffff));
        }
    }
}
