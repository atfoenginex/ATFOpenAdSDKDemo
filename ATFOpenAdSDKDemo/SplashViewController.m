#import "DemoAdPage.h"

@interface SplashViewController () <ATFOAdSplashDelegate>
@property (nonatomic, strong) ATFOSplashAd *ad;
@property (nonatomic) BOOL didRequestShow;
@property (nonatomic, strong) UISwitch *autoShow;
@end

@implementation SplashViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupPage:@"开屏" slotKey:@"splash" defaultID:DEMO_SPLASH_SLOT_ID];
    UILabel *label = [UILabel new];
    label.text = @"加载后自动展示";
    self.autoShow = [UISwitch new];
    UIStackView *option = [self row:@[label, self.autoShow]];
    [self.content insertArrangedSubview:option atIndex:3];
}

// 接入时照抄这段：控制器遵循 ATFOAdSplashDelegate，强引用广告直到展示结束。
- (void)loadSlot:(NSString *)slotID {
    ATFOAdSlot *slot = [[ATFOAdSlot alloc] initWithSlotID:slotID AdType:ATFOpenSDKAdTypeSplash
                                                   adSize:self.view.window.bounds.size];
    self.ad = [[ATFOSplashAd alloc] initWithSlot:slot];
    self.ad.rootViewController = self;
    self.ad.delegate = self;
    self.didRequestShow = NO;
    [self.ad loadAdData];
}

- (BOOL)isAdValid {
    return self.ad.isValid;
}

- (void)showAd {
    if (self.didRequestShow || !self.ad.isValid) {
        [self log:@"请先加载一条有效的广告"];
        return;
    }
    self.didRequestShow = YES;
    [self.ad showSplashInRootViewController:self];
}

- (void)atfo_splashLoadedBy:(ATFOSplashAd *)ad with:(ATFOAdInfo *)info {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (ad != self.ad) return;
        [self log:[NSString stringWithFormat:@"atfo_splashLoadedBy  分类=%@", info.adFirstCategory ?: @"无"]];
        if (self.autoShow.isOn && self.view.window && !self.didRequestShow) [self showAd];
    });
}

- (void)atfo_splashLoadFailedBy:(ATFOSplashAd *)ad with:(NSError *)error {
    [self logError:error callback:@"atfo_splashLoadFailedBy"];
}

- (void)atfo_splashShowSuccessBy:(ATFOSplashAd *)ad {
    [self log:@"atfo_splashShowSuccessBy"];
}

- (void)atfo_splashShowFailedBy:(ATFOSplashAd *)ad with:(NSError *)error {
    [self logError:error callback:@"atfo_splashShowFailedBy"];
}

- (void)atfo_splashClickBy:(ATFOSplashAd *)ad {
    [self log:@"atfo_splashClickBy"];
}

- (void)atfo_splashCloseBy:(ATFOSplashAd *)ad {
    [self log:@"atfo_splashCloseBy"];
}

- (void)destroyAd {
    self.ad.delegate = nil;
    [self.ad destroyAd];
    self.ad = nil;
}
// 接入示例结束

@end
