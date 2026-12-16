#import "DemoPage.h"

// 只复用表单、日志和按钮。每个 .m 独立展示一种广告的 SDK 调用。
@interface DemoAdPage : DemoPage
@property (nonatomic, strong, readonly) UIStackView *container;
- (void)setupPage:(NSString *)title slotKey:(NSString *)key defaultID:(NSString *)defaultID;
- (void)loadSlot:(NSString *)slotID;
- (BOOL)isAdValid;
- (void)showAd;
- (void)destroyAd;
@end

@interface SplashViewController : DemoAdPage
@end
@interface InterstitialViewController : DemoAdPage
@end
@interface RewardViewController : DemoAdPage
@end
@interface FeedViewController : DemoAdPage
@end
@interface NativeFeedViewController : DemoAdPage
@end
