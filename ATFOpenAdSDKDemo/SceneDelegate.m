#import "SceneDelegate.h"
#import "AppDelegate.h"
#import "ViewController.h"
#import "LaunchSplashViewController.h"

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session
      options:(UISceneConnectionOptions *)options {
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    ViewController *home = [ViewController new];
    AppDelegate *app = AppDelegate.current;
    UIViewController *root = home;
    if (app.config.launchSplash && (!app.result || app.ready)) {
        LaunchSplashViewController *launch = [LaunchSplashViewController new];
        launch.home = home;
        root = launch;
    }
    self.window.rootViewController = [[UINavigationController alloc] initWithRootViewController:root];
    [self.window makeKeyAndVisible];
}

@end
