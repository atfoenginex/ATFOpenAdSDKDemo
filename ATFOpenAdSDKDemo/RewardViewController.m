#import "DemoAdPage.h"

@interface RewardViewController () <ATFOAdRewardVideoDelegate>
@property (nonatomic, strong) ATFORewardVideoAd *ad;
@property (nonatomic) BOOL didRequestShow;
@end

@implementation RewardViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupPage:@"激励视频" slotKey:@"reward" defaultID:DEMO_REWARD_SLOT_ID];
}

// 接入时照抄这段：控制器遵循 ATFOAdRewardVideoDelegate，强引用广告直到展示结束。
- (void)loadSlot:(NSString *)slotID {
    ATFOAdSlot *slot = [[ATFOAdSlot alloc] initWithSlotID:slotID AdType:ATFOpenSDKAdTypeRewardVideo
                                                   adSize:self.view.window.bounds.size];
    self.ad = [[ATFORewardVideoAd alloc] initWithSlot:slot];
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
    [self.ad showRewardVideoAdFromRootViewController:self];
}

- (void)atfo_rewardVideoLoadedBy:(ATFORewardVideoAd *)ad with:(ATFOAdInfo *)info {
    [self log:[NSString stringWithFormat:@"atfo_rewardVideoLoadedBy  分类=%@", info.adFirstCategory ?: @"无"]];
}

- (void)atfo_rewardVideoLoadFailedBy:(ATFORewardVideoAd *)ad with:(NSError *)error {
    [self logError:error callback:@"atfo_rewardVideoLoadFailedBy"];
}

- (void)atfo_rewardVideoShowSuccessBy:(ATFORewardVideoAd *)ad {
    [self log:@"atfo_rewardVideoShowSuccessBy"];
}

- (void)atfo_rewardVideoShowFailedBy:(ATFORewardVideoAd *)ad with:(NSError *)error {
    [self logError:error callback:@"atfo_rewardVideoShowFailedBy"];
}

- (void)atfo_rewardVideoClickBy:(ATFORewardVideoAd *)ad {
    [self log:@"atfo_rewardVideoClickBy"];
}

- (void)atfo_rewardVideoClickSkipBy:(ATFORewardVideoAd *)ad {
    [self log:@"atfo_rewardVideoClickSkipBy"];
}

- (void)atfo_rewardVideoPlayFinishedBy:(ATFORewardVideoAd *)ad error:(NSError *)error {
    if (error) {
        [self logError:error callback:@"atfo_rewardVideoPlayFinishedBy"];
    } else {
        [self log:@"atfo_rewardVideoPlayFinishedBy  播放完成"];
    }
}

- (void)atfo_rewardVideoDidRewardBy:(ATFORewardVideoAd *)ad verify:(BOOL)verify {
    // 根据校验结果处理奖励，播放结束和关闭回调都不能作为发奖依据。
    [self log:[NSString stringWithFormat:@"atfo_rewardVideoDidRewardBy  verify=%@", verify ? @"YES" : @"NO"]];
}

- (void)atfo_rewardVideoCloseBy:(ATFORewardVideoAd *)ad {
    [self log:@"atfo_rewardVideoCloseBy"];
}

- (void)destroyAd {
    self.ad.delegate = nil;
    [self.ad destroyAd];
    self.ad = nil;
}
// 接入示例结束

@end
