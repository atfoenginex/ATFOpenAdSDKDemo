#import "DemoPage.h"

@interface DemoPage ()
@property (nonatomic, strong) UITextView *logView;
@property (nonatomic, strong) NSDateFormatter *clock;
@end

@implementation DemoPage

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;
    UIScrollView *scroll = [UIScrollView new];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    scroll.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    [self.view addSubview:scroll];

    _content = [UIStackView new];
    self.content.axis = UILayoutConstraintAxisVertical;
    self.content.spacing = 10;
    self.content.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:self.content];

    // 普通屏幕由日志填满剩余空间。横屏、键盘弹出或素材较高时整页可滚动。
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    UILayoutGuide *frame = scroll.frameLayoutGuide;
    UILayoutGuide *area = scroll.contentLayoutGuide;
    NSLayoutConstraint *fit = [self.content.heightAnchor constraintEqualToAnchor:frame.heightAnchor constant:-24];
    fit.priority = 249;
    NSLayoutConstraint *bottom = [scroll.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor];
    bottom.priority = 999;
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:safe.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor],
        [scroll.bottomAnchor constraintLessThanOrEqualToAnchor:self.view.keyboardLayoutGuide.topAnchor],
        bottom,
        [self.content.topAnchor constraintEqualToAnchor:area.topAnchor constant:12],
        [self.content.bottomAnchor constraintEqualToAnchor:area.bottomAnchor constant:-12],
        [self.content.leadingAnchor constraintEqualToAnchor:area.leadingAnchor constant:16],
        [self.content.trailingAnchor constraintEqualToAnchor:area.trailingAnchor constant:-16],
        [self.content.widthAnchor constraintEqualToAnchor:frame.widthAnchor constant:-32],
        [self.content.heightAnchor constraintGreaterThanOrEqualToAnchor:frame.heightAnchor constant:-24],
        fit
    ]];
}

- (UIButton *)button:(NSString *)title action:(SEL)action {
    UIButtonConfiguration *style = UIButtonConfiguration.tintedButtonConfiguration;
    style.title = title;
    style.contentInsets = NSDirectionalEdgeInsetsMake(6, 4, 6, 4);
    style.cornerStyle = UIButtonConfigurationCornerStyleMedium;
    UIButton *button = [UIButton buttonWithConfiguration:style primaryAction:nil];
    button.titleLabel.numberOfLines = 1;
    button.titleLabel.adjustsFontSizeToFitWidth = YES;
    button.titleLabel.minimumScaleFactor = 0.7;
    [button.heightAnchor constraintEqualToConstant:42].active = YES;
    [button addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return button;
}

- (UITextField *)field:(NSString *)placeholder text:(NSString *)text {
    UITextField *field = [UITextField new];
    field.placeholder = placeholder;
    field.accessibilityLabel = placeholder;
    field.text = text;
    field.font = [UIFont monospacedDigitSystemFontOfSize:16 weight:UIFontWeightRegular];
    field.borderStyle = UITextBorderStyleRoundedRect;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.clearButtonMode = UITextFieldViewModeWhileEditing;
    field.returnKeyType = UIReturnKeyDone;
    field.delegate = self;
    [field setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    return field;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    return [textField resignFirstResponder];
}

- (UIStackView *)row:(NSArray<UIView *> *)views {
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:views];
    row.spacing = 8;
    return row;
}

- (void)addLogArea {
    UILabel *label = [UILabel new];
    label.text = @"运行日志";
    label.font = [UIFont boldSystemFontOfSize:16];
    UIButton *clear = [UIButton buttonWithType:UIButtonTypeSystem];
    [clear setTitle:@"清除日志" forState:UIControlStateNormal];
    [clear addTarget:self action:@selector(clearLog) forControlEvents:UIControlEventTouchUpInside];
    [self.content addArrangedSubview:[self row:@[label, clear]]];

    self.logView = [UITextView new];
    self.logView.editable = NO;
    self.logView.backgroundColor = UIColor.secondarySystemBackgroundColor;
    self.logView.layer.cornerRadius = 10;
    self.logView.font = [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightRegular];
    self.logView.textColor = UIColor.labelColor;
    [self.logView.heightAnchor constraintGreaterThanOrEqualToConstant:112].active = YES;
    [self.content addArrangedSubview:self.logView];

    self.clock = [NSDateFormatter new];
    self.clock.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    self.clock.dateFormat = @"HH:mm:ss.SSS";
}

- (void)clearLog {
    self.logView.text = @"";
}

- (void)log:(NSString *)message {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self log:message]; });
        return;
    }
    [self loadViewIfNeeded];
    NSString *line = [NSString stringWithFormat:@"%@  %@\n", [self.clock stringFromDate:NSDate.date], message];
    self.logView.text = [self.logView.text stringByAppendingString:line];
    [self.logView scrollRangeToVisible:NSMakeRange(self.logView.text.length, 0)];
}

- (void)logError:(NSError *)error callback:(NSString *)callback {
    [self log:[NSString stringWithFormat:@"%@  %@", callback, DemoError(error)]];
}

@end
