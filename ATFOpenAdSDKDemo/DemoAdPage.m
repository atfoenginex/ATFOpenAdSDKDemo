#import "DemoAdPage.h"
#import "AppDelegate.h"

@interface DemoAdPage ()
@property (nonatomic, copy) NSString *slotKey;
@property (nonatomic, copy) NSString *defaultID;
@property (nonatomic, strong) UITextField *slotField;
@end

@implementation DemoAdPage

- (void)setupPage:(NSString *)title slotKey:(NSString *)key defaultID:(NSString *)defaultID {
    self.title = title;
    self.slotKey = key;
    self.defaultID = defaultID;
    UILabel *label = [UILabel new];
    label.text = @"广告位 ID";
    label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    self.slotField = [self field:@"广告位 ID" text:[DemoConfig slotForPage:key defaultID:defaultID]];
    [self.slotField addTarget:self action:@selector(slotChanged) forControlEvents:UIControlEventEditingChanged];
    UIButton *reset = [self button:@"恢复默认" action:@selector(resetSlot)];
    [reset.widthAnchor constraintEqualToConstant:94].active = YES;
    [self.content addArrangedSubview:[self row:@[label, self.slotField, reset]]];

    _container = [UIStackView new];
    self.container.axis = UILayoutConstraintAxisVertical;
    self.container.hidden = YES;
    [self.content addArrangedSubview:self.container];

    UIStackView *actions = [self row:@[
        [self button:@"加载" action:@selector(loadTapped)],
        [self button:@"是否有效" action:@selector(checkTapped)],
        [self button:@"展示" action:@selector(showTapped)],
        [self button:@"销毁" action:@selector(destroyTapped)]
    ]];
    actions.distribution = UIStackViewDistributionFillEqually;
    [self.content addArrangedSubview:actions];
    [self addLogArea];
}

- (void)slotChanged {
    [self destroyAd];
    [DemoConfig saveSlot:DemoTrim(self.slotField.text) forPage:self.slotKey];
}

- (void)resetSlot {
    [self.view endEditing:YES];
    [self destroyAd];
    self.slotField.text = self.defaultID;
    [DemoConfig saveSlot:nil forPage:self.slotKey];
    [self log:[@"已恢复默认广告位 " stringByAppendingString:self.defaultID]];
}

- (void)loadTapped {
    [self.view endEditing:YES];
    AppDelegate *app = AppDelegate.current;
    if (!app.ready) {
        [self log:app.result ?: @"请等待 SDK 初始化完成"];
        return;
    }
    NSString *slotID = DemoTrim(self.slotField.text);
    if (!slotID.length) {
        [self log:@"请填写广告位 ID"];
        return;
    }
    [self destroyAd];
    [self log:[@"loadAdData  slotID=" stringByAppendingString:slotID]];
    [self loadSlot:slotID];
}

- (void)checkTapped {
    [self.view endEditing:YES];
    [self log:self.isAdValid ? @"isValid = YES" : @"isValid = NO"];
}

- (void)showTapped {
    [self.view endEditing:YES];
    [self showAd];
}

- (void)destroyTapped {
    [self.view endEditing:YES];
    [self destroyAd];
    [self log:@"已清理广告"];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    // 展示全屏广告时控制器仍在导航栈中，等用户返回上一级才清理。
    if (!self.navigationController || self.isMovingFromParentViewController) [self destroyAd];
}

- (void)loadSlot:(NSString *)slotID {}
- (BOOL)isAdValid { return NO; }
- (void)showAd {}
- (void)destroyAd {}

@end
