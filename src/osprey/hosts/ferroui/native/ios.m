// [FLUTTER-RENDERER-HOST] The iOS shell of the native host (host.h; docs/c-abi.md of FerroUI, section 30.3): UIKit
// runs the app in one scene, whose view holds the FerroUI view, laid out below the status bar; the strip under the
// status bar takes the app bar's colour as Flutter's `AppBar` extends under it. `OSPREY_IOS_SMOKE_TAPS=<n>` taps the
// floating action button n times, reporting the frame's texts at each step.
#import <UIKit/UIKit.h>
#include "host.h"
#include <unistd.h>

@interface FlospreyHostController : UIViewController
@property(nonatomic) FerroHandle ferroView;
@end

@implementation FlospreyHostController
- (BOOL)edgeToEdge {
    return [[NSBundle.mainBundle objectForInfoDictionaryKey:@"FlospreyEdgeToEdge"] boolValue];
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return self.edgeToEdge ? UIStatusBarStyleLightContent : UIStatusBarStyleDefault;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.ferroView = ferro_view_create((__bridge void *)self.view, FERRO_VIEW_UIVIEW);
    host_show(self.ferroView);
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGSize size = self.view.bounds.size;
    ferro_view_set_bounds(self.ferroView, 0, 0, size.width, size.height);
    host_resize(size.width, size.height, self.edgeToEdge ? 0 : self.view.safeAreaInsets.top);
}
@end

@interface FlospreySceneDelegate : UIResponder <UIWindowSceneDelegate>
@property(nonatomic, strong) UIWindow *window;
@end

@implementation FlospreySceneDelegate
- (void)scene:(UIScene *)scene willConnectToSession:(__unused UISceneSession *)session
      options:(__unused UISceneConnectionOptions *)options {
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    self.window.rootViewController = [FlospreyHostController new];
    [self.window makeKeyAndVisible];
    host_drive("OSPREY_IOS_SMOKE_TAPS", NULL);
}
@end

@interface FlospreyHostDelegate : UIResponder <UIApplicationDelegate>
@end

@implementation FlospreyHostDelegate
- (BOOL)application:(__unused UIApplication *)application
    didFinishLaunchingWithOptions:(__unused NSDictionary *)options {
    // The Material fonts sit beside the executable in the bundle.
    return host_start(NSBundle.mainBundle.bundlePath.UTF8String, UIScreen.mainScreen.scale,
                      NSHomeDirectory().fileSystemRepresentation, NSLocale.preferredLanguages.firstObject.UTF8String);
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        // A relative BENCH_OUT lands in the app's own container, where devicectl can copy it from.
        if (chdir(NSHomeDirectory().fileSystemRepresentation) != 0) perror("chdir");
        return UIApplicationMain(argc, argv, nil, NSStringFromClass(FlospreyHostDelegate.class));
    }
}
