#import "LaunchSplashViewController.h"
#import "ViewController.h"
#import "AppDelegate.h"

@interface LaunchSplashViewController () <ATFOAdSplashDelegate>
@property (nonatomic, strong) ATFOSplashAd *ad;
@property (nonatomic) BOOL started;
@property (nonatomic) BOOL showing;
@property (nonatomic) BOOL finished;
@end

@implementation LaunchSplashViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    UIActivityIndicatorView *spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    spinner.center = self.view.center;
    spinner.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleRightMargin |
                               UIViewAutoresizingFlexibleTopMargin | UIViewAutoresizingFlexibleBottomMargin;
    [self.view addSubview:spinner];
    [spinner startAnimating];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.started) return;
    self.started = YES;
    [self.home loadViewIfNeeded];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(startWhenReady:)
                                              name:DemoInitializationFinished object:nil];
    [self startWhenReady:nil];

    // 只限制等待初始化和加载的时间，广告展示期间由 SDK 管理关闭。
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 6 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        if (!weakSelf.showing && !weakSelf.finished) {
            [weakSelf.home log:@"冷启动等待超时，进入首页"];
            [weakSelf finish];
        }
    });
}

- (void)finish {
    if (self.finished) return;
    self.finished = YES;
    self.ad.delegate = nil;
    [self.ad destroyAd];
    self.ad = nil;
    [self.navigationController setViewControllers:@[self.home] animated:NO];
}

// 接入时照抄这段：等初始化完成且启动页可见，再加载一次开屏。
- (void)startWhenReady:(NSNotification *)notification {
    AppDelegate *app = AppDelegate.current;
    if (!app.result || self.finished || self.ad) return;
    if (!app.ready) {
        [self finish];
        return;
    }
    NSString *slotID = [DemoConfig slotForPage:@"splash" defaultID:DEMO_SPLASH_SLOT_ID];
    if (!slotID.length) {
        [self.home log:@"冷启动开屏广告位为空，跳过加载"];
        [self finish];
        return;
    }
    [self.home log:[@"冷启动 loadAdData  slotID=" stringByAppendingString:slotID]];
    ATFOAdSlot *slot = [[ATFOAdSlot alloc] initWithSlotID:slotID AdType:ATFOpenSDKAdTypeSplash
                                                   adSize:self.view.window.bounds.size];
    self.ad = [[ATFOSplashAd alloc] initWithSlot:slot];
    self.ad.rootViewController = self;
    self.ad.delegate = self;
    [self.ad loadAdData];
}

- (void)atfo_splashLoadedBy:(ATFOSplashAd *)ad with:(ATFOAdInfo *)info {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.finished || self.showing || ad != self.ad) return;
        [self.home log:@"atfo_splashLoadedBy  冷启动"];
        if (!ad.isValid || !self.view.window) {
            [self.home log:@"冷启动开屏已失效或页面不可见"];
            [self finish];
            return;
        }
        self.showing = YES;
        [ad showSplashInRootViewController:self];
    });
}

- (void)atfo_splashLoadFailedBy:(ATFOSplashAd *)ad with:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.home logError:error callback:@"atfo_splashLoadFailedBy"];
        [self finish];
    });
}

- (void)atfo_splashShowFailedBy:(ATFOSplashAd *)ad with:(NSError *)error {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.home logError:error callback:@"atfo_splashShowFailedBy"];
        [self finish];
    });
}

- (void)atfo_splashShowSuccessBy:(ATFOSplashAd *)ad {
    [self.home log:@"atfo_splashShowSuccessBy  冷启动"];
}

- (void)atfo_splashClickBy:(ATFOSplashAd *)ad {
    [self.home log:@"atfo_splashClickBy  冷启动"];
}

- (void)atfo_splashCloseBy:(ATFOSplashAd *)ad {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.home log:@"atfo_splashCloseBy  冷启动"];
        [self finish];
    });
}
// 接入示例结束

@end
