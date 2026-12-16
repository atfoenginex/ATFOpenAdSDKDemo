#import "DemoAdPage.h"
#import "ATFOpenAdSDKDemo-Swift.h"

@interface NativeFeedViewController () <ATFOAdFeedDelegate>
@property (nonatomic, strong) ATFOFeedAd *ad;
@property (nonatomic) BOOL didRender;
@property (nonatomic, strong) id<ATFOUnifiedNativeAdObject> material;
@property (nonatomic, strong) UIView *nativeContainer;
@end

@implementation NativeFeedViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupPage:@"信息流（自渲染）" slotKey:@"native" defaultID:DEMO_NATIVE_SLOT_ID];
}

// 接入时照抄这段：遵循 ATFOAdFeedDelegate，使用自渲染广告位，按实际可用宽度请求。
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

// SDK 提供容器，媒体负责排版素材和指定可点击区域。这里仅注册操作按钮。
- (void)atfo_feedBeginRenderBy:(ATFOFeedAd *)ad with:(id<ATFOUnifiedNativeAdObject>)object at:(UIView *)view {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self bindAd:ad material:object container:view];
        });
        return;
    }
    [self bindAd:ad material:object container:view];
}

- (void)bindAd:(ATFOFeedAd *)ad material:(id<ATFOUnifiedNativeAdObject>)object container:(UIView *)view {
    if (ad != self.ad) return;
    if (!object || !view) {
        [self log:@"atfo_feedBeginRenderBy  缺少素材或容器"];
        return;
    }
    [self log:[NSString stringWithFormat:@"atfo_feedBeginRenderBy  素材类型=%ld", (long)object.atfoMaterialType]];
    self.material = object;
    self.nativeContainer = view;
    FeedSelfRenderView *card = [[FeedSelfRenderView alloc] initWithMaterial:object];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [view addSubview:card];
    [NSLayoutConstraint activateConstraints:@[
        [card.leadingAnchor constraintEqualToAnchor:view.leadingAnchor],
        [card.trailingAnchor constraintEqualToAnchor:view.trailingAnchor],
        [card.topAnchor constraintEqualToAnchor:view.topAnchor],
        [card.bottomAnchor constraintEqualToAnchor:view.bottomAnchor]
    ]];
    [card.closeButton addTarget:self action:@selector(closeCard) forControlEvents:UIControlEventTouchUpInside];
    [object registerContainer:view clickableViews:@[card.actionButton]];
}

- (void)closeCard {
    [self log:@"关闭自渲染广告"];
    [self destroyAd];
}

- (void)atfo_feedRenderedBy:(ATFOFeedAd *)ad {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (ad != self.ad) return;
        UIView *view = ad.adView ?: self.nativeContainer;
        if (!view || !self.material) {
            [self log:@"atfo_feedRenderedBy  未收到自渲染素材或容器，请核对广告位类型"];
            [self destroyAd];
            return;
        }
        // 卡片内部从标题到操作按钮的约束决定容器高度。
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
    [self.material unregisterData];
    self.material = nil;
    self.nativeContainer = nil;
    [self.container.arrangedSubviews.firstObject removeFromSuperview];
    self.container.hidden = YES;
    [self.ad destroyAd];
    self.ad = nil;
}
// 接入示例结束

@end
