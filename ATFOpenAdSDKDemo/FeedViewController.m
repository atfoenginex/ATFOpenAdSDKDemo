#import "DemoAdPage.h"

@interface FeedViewController () <ATFOAdFeedDelegate>
@property (nonatomic, strong) ATFOFeedAd *ad;
@property (nonatomic) BOOL didRender;
@end

@implementation FeedViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupPage:@"信息流（模板）" slotKey:@"feed" defaultID:DEMO_FEED_SLOT_ID];
}

// 接入时照抄这段：遵循 ATFOAdFeedDelegate，使用模板广告位，按实际可用宽度请求。
- (void)loadSlot:(NSString *)slotID {
    CGFloat width = self.content.bounds.size.width;
    ATFOAdSlot *slot = [[ATFOAdSlot alloc] initWithSlotID:slotID AdType:ATFOpenSDKAdTypeFeed
                                                   adSize:CGSizeMake(width, width * 114 / 358)];
    self.ad = [[ATFOFeedAd alloc] initWithSlot:slot];
    self.ad.rootViewController = self;
    self.ad.delegate = self;
    self.didRender = NO;
    [self.ad loadAdData];
}

- (BOOL)isAdValid {
    return self.ad.isValid;
}

- (void)showAd {
    if (self.didRender || !self.ad.isValid) {
        [self log:@"请先加载一条有效的广告"];
        return;
    }
    self.didRender = YES;
    [self log:@"render"];
    [self.ad render];
}

- (void)atfo_feedLoadedBy:(ATFOFeedAd *)ad with:(ATFOAdInfo *)info {
    [self log:[NSString stringWithFormat:@"atfo_feedLoadedBy  分类=%@", info.adFirstCategory ?: @"无"]];
}

- (void)atfo_feedLoadFailedBy:(ATFOFeedAd *)ad with:(NSError *)error {
    [self logError:error callback:@"atfo_feedLoadFailedBy"];
}

- (void)atfo_feedRenderedBy:(ATFOFeedAd *)ad {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (ad != self.ad) return;
        UIView *view = ad.adView;
        if (!view) {
            [self log:@"atfo_feedRenderedBy  未返回广告视图"];
            [self destroyAd];
            return;
        }
        // 优先采用 SDK 渲染出的实际高度，纯约束布局则由内容撑开。
        CGFloat height = view.bounds.size.height;
        if (height > 0) {
            [view.heightAnchor constraintEqualToConstant:height].active = YES;
        }
        self.container.hidden = NO;
        [self.container addArrangedSubview:view];
        [self log:@"atfo_feedRenderedBy  已添加到页面"];
    });
}

- (void)atfo_feedRenderFailBy:(ATFOFeedAd *)ad with:(NSError *)error {
    [self logError:error callback:@"atfo_feedRenderFailBy"];
}

- (void)atfo_feedDidBecomeVisibleBy:(ATFOFeedAd *)ad {
    [self log:@"atfo_feedDidBecomeVisibleBy"];
}

- (void)atfo_feedClickBy:(ATFOFeedAd *)ad {
    [self log:@"atfo_feedClickBy"];
}

- (void)atfo_feedDislikeCloseBy:(ATFOFeedAd *)ad {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (ad != self.ad) return;
        [self log:@"atfo_feedDislikeCloseBy"];
        [self destroyAd];
    });
}

- (void)destroyAd {
    self.ad.delegate = nil;
    [self.container.arrangedSubviews.firstObject removeFromSuperview];
    self.container.hidden = YES;
    [self.ad destroyAd];
    self.ad = nil;
}
// 接入示例结束

@end
