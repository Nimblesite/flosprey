// [FLUTTER-RENDERER-HOST] The iOS host of a Dart-flavor Flutter app over FerroUI's C ABI (docs/c-abi.md of FerroUI,
// section 30.3): UIKit runs the app, FerroUI draws one view of it, and the Osprey app (exports of `app.ospml`)
// records a frame on each layout and tap, which the view's render callback replays below the status bar. The frame
// runs here, called from the host, never inside a FerroUI callback (osprey#797). `OSPREY_IOS_SMOKE_TAPS=<n>` taps
// the floating action button n times, reporting the frame's texts at each step.
#import <UIKit/UIKit.h>
#include "ferroui.h"

// The exports of the Osprey app (src/osprey/hosts/ferroui/app.ospml and its entry), as `osprey build` declares them.
int32_t osprey_main(void);
int64_t osprey_flutter_ferroui_start(const char *folder, double ratio);
int64_t osprey_flutter_ferroui_frame(double w, double h, bool tapped, double x, double y);
int64_t osprey_flutter_ferroui_render(int64_t context);
int64_t osprey_flutter_ferroui_topColour(double width);
int64_t osprey_flutter_ferroui_smoke(double w, double h, int64_t step, int64_t taps);

static FerroHandle content;
static int64_t generation_property;
static int64_t generation;
static double width, height, top;

// Asks the view to render again: the generation is a property that affects rendering.
static void redraw(void) {
    generation += 1;
    ferro_set_i64(content, generation_property, generation);
}

// Records one frame of the app below the status bar, with a tap at `x`, `y` of the view or none.
static void frame(bool tapped, double x, double y) {
    if (width <= 0 || height <= top) return;
    if (osprey_flutter_ferroui_frame(width, height - top, tapped, x, y - top) < 0) NSLog(@"refused frame");
    redraw();
}

static FerroStatus render(__unused void *data, __unused FerroHandle object, int64_t context) {
    ferro_draw_push_transform(context, 1, 0, 0, 1, 0, top);
    osprey_flutter_ferroui_render(context);
    ferro_draw_pop(context);
    ferro_draw_rect(context, 0, 0, width, top, 0, 0, ferro_draw_brush(osprey_flutter_ferroui_topColour(width)), 0);
    return FERRO_OK;
}

// A released pointer is a tap, recorded once the callback returns.
static FerroStatus pointer(__unused void *data, __unused FerroHandle object, int32_t kind, double x, double y, __unused int64_t modifiers) {
    if (kind != FERRO_POINTER_RELEASED) return FERRO_OK;
    dispatch_async(dispatch_get_main_queue(), ^{ frame(true, x, y); });
    return 1;
}

// Step `step` of a smoke run of `taps`, 0.7 s apart after 1.5 s.
static void smoke(int64_t step, int64_t taps) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((1.5 + 0.7 * step) * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        osprey_flutter_ferroui_smoke(width, height - top, step, taps);
        fflush(stdout);
        redraw();
        if (step < taps) smoke(step + 1, taps);
    });
}

@interface FlutterHostController : UIViewController
@property(nonatomic) FerroHandle ferroView;
@end

@implementation FlutterHostController
- (void)viewDidLoad {
    [super viewDidLoad];
    int64_t class = ferro_class_register("FlutterView", -1, FERRO_BASE_CONTROL);
    generation_property = ferro_property_register(class, "Generation", -1, FERRO_SIGNAL_I64, 0, NULL,
                                                  FERRO_PROPERTY_AFFECTS_RENDER);
    ferro_class_on_render(class, render);
    ferro_class_on_pointer(class, pointer);
    content = ferro_create(class);
    self.ferroView = ferro_view_create((__bridge void *)self.view, FERRO_VIEW_UIVIEW);
    ferro_set_handle(self.ferroView, ferro_property_id("Content", -1), content);
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGRect bounds = self.view.bounds;
    ferro_view_set_bounds(self.ferroView, 0, 0, bounds.size.width, bounds.size.height);
    width = bounds.size.width, height = bounds.size.height, top = self.view.safeAreaInsets.top;
    frame(false, 0, 0);
}
@end

// The app's one scene shows the Flutter view.
@interface FlutterSceneDelegate : UIResponder <UIWindowSceneDelegate>
@property(nonatomic, strong) UIWindow *window;
@end

@implementation FlutterSceneDelegate
- (void)scene:(UIScene *)scene willConnectToSession:(__unused UISceneSession *)session options:(__unused UISceneConnectionOptions *)options {
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    self.window.rootViewController = [FlutterHostController new];
    [self.window makeKeyAndVisible];
    const char *taps = getenv("OSPREY_IOS_SMOKE_TAPS");
    if (taps != NULL && *taps != '\0') smoke(0, atoll(taps));
}
@end

@interface FlutterHostDelegate : UIResponder <UIApplicationDelegate>
@end

@implementation FlutterHostDelegate
- (BOOL)application:(__unused UIApplication *)application didFinishLaunchingWithOptions:(__unused NSDictionary *)options {
    if (osprey_main() != 0 || ferro_app_init_hosted(0) != FERRO_OK) {
        NSLog(@"the app did not start: %s", ferro_last_error());
        return NO;
    }
    // The Material fonts sit beside the executable in the bundle.
    if (osprey_flutter_ferroui_start(NSBundle.mainBundle.bundlePath.UTF8String, UIScreen.mainScreen.scale) != 0) return NO;
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(FlutterHostDelegate.class));
    }
}
