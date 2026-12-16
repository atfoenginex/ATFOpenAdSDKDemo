#import "DemoAdPage.h"

@interface InterstitialViewController () <ATFOAdInterstitialDelegate>
@property (nonatomic, strong) ATFOInterstitialAd *ad;
@property (nonatomic) BOOL didRequestShow;
@end

@implementation InterstitialViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupPage:@"插屏" slotKey:@"interstitial" defaultID:DEMO_INTERSTITIAL_SLOT_ID];
}

// 接入时照抄这段：控制器遵循 ATFOAdInterstitialDelegate，强引用广告直到展示结束。
- (void)loadSlot:(NSString *)slotID {
    ATFOAdSlot *slot = [[ATFOAdSlot alloc] initWithSlotID:slotID AdType:ATFOpenSDKAdTypeInterstitial
                                                   adSize:self.view.window.bounds.size];
    self.ad = [[ATFOInterstitialAd alloc] initWithSlot:slot];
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
    [self.ad showInterstitialInRootViewController:self];
}

- (void)atfo_interstitialLoadedBy:(ATFOInterstitialAd *)ad with:(ATFOAdInfo *)info {
    [self log:[NSString stringWithFormat:@"atfo_interstitialLoadedBy  分类=%@", info.adFirstCategory ?: @"无"]];
}

- (void)atfo_interstitialLoadFailedBy:(ATFOInterstitialAd *)ad with:(NSError *)error {
    [self logError:error callback:@"atfo_interstitialLoadFailedBy"];
}

- (void)atfo_interstitialShowSuccessBy:(ATFOInterstitialAd *)ad {
    [self log:@"atfo_interstitialShowSuccessBy"];
}

- (void)atfo_interstitialShowFailedBy:(ATFOInterstitialAd *)ad with:(NSError *)error {
    [self logError:error callback:@"atfo_interstitialShowFailedBy"];
}

- (void)atfo_interstitialClickBy:(ATFOInterstitialAd *)ad {
    [self log:@"atfo_interstitialClickBy"];
}

- (void)atfo_interstitialCloseBy:(ATFOInterstitialAd *)ad {
    [self log:@"atfo_interstitialCloseBy"];
}

- (void)destroyAd {
    self.ad.delegate = nil;
    [self.ad destroyAd];
    self.ad = nil;
}
// 接入示例结束

@end
