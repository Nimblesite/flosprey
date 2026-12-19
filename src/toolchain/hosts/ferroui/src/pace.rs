//! [FLUTTER-HOST-VSYNC] Paces the desktop host's frames to the display, as Flutter's scheduler does.
//!
//! A frame asked for is drawn on the UI thread at the next tick of `FerroUI`'s render loop (the display link), at
//! most one a tick.

use ferroui_base::rendering::{IRenderLoop, IRenderLoopTask};
use ferroui_base::threading::{Dispatcher, DispatcherPriority};
use ferroui_base::{FerroLocator, LocatorExtensions};
use std::cell::RefCell;
use std::rc::Rc;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::Arc;

/// What the render loop's thread shares with the UI thread.
#[derive(Default)]
struct Requests {
    /// A frame is asked for.
    wanted: AtomicBool,
    /// A frame is posted to the UI thread and not yet drawn.
    posted: AtomicBool,
}

/// The render loop's task: on a tick, posts the frame asked for unless the last one is still being drawn.
struct Tick(Arc<Requests>);

impl IRenderLoopTask for Tick {
    fn render(&self) -> bool {
        if !self.0.posted.load(Ordering::SeqCst) && self.0.wanted.swap(false, Ordering::SeqCst) {
            self.0.posted.store(true, Ordering::SeqCst);
            let requests = Arc::clone(&self.0);
            Dispatcher::ui_thread().post(move || draw(&requests), DispatcherPriority::RENDER);
        }
        self.0.wanted.load(Ordering::SeqCst) || self.0.posted.load(Ordering::SeqCst)
    }
}

/// The paced painter of the UI thread.
struct Pacer {
    /// Shared with the task.
    requests: Arc<Requests>,
    /// `FerroUI`'s render loop; `None` draws each frame when asked.
    render_loop: Option<Arc<dyn IRenderLoop>>,
    /// Draws one frame.
    paint: Rc<dyn Fn()>,
}

thread_local! {
    /// The pacer, once started.
    static PACER: RefCell<Option<Pacer>> = const { RefCell::new(None) };
}

/// Draws the posted frame, then lets the next tick post another.
fn draw(requests: &Requests) {
    if let Some(paint) = PACER.with_borrow(|slot| slot.as_ref().map(|pacer| Rc::clone(&pacer.paint))) {
        paint();
    }
    requests.posted.store(false, Ordering::SeqCst);
}

/// Paces `paint` to the render loop of the platform `FerroUI` started; call on the UI thread.
pub fn start(paint: Rc<dyn Fn()>) {
    let requests = Arc::new(Requests::default());
    let render_loop = FerroLocator::current().get_service::<Arc<dyn IRenderLoop>>().map(|found| Arc::clone(&found));
    if let Some(found) = &render_loop {
        found.add(Arc::new(Tick(Arc::clone(&requests))));
    }
    PACER.set(Some(Pacer { requests, render_loop, paint }));
}

/// Asks for a frame at the next tick; one already asked for is not drawn twice.
pub fn request() {
    let asked = PACER.with_borrow(|slot| {
        let pacer = slot.as_ref()?;
        pacer.requests.wanted.store(true, Ordering::SeqCst);
        Some((pacer.render_loop.clone(), Rc::clone(&pacer.paint)))
    });
    match asked {
        Some((Some(render_loop), _)) => render_loop.wakeup(),
        Some((None, paint)) => paint(),
        None => {}
    }
}
