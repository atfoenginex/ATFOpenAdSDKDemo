#import "DemoPage.h"

@interface SettingsViewController ()
@property (nonatomic, strong) UITextField *appID;
@property (nonatomic, strong) UITextField *mediaID;
@property (nonatomic, strong) UISegmentedControl *environment;
@property (nonatomic, strong) UISwitch *launch;
@end

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"设置";
    DemoConfig *config = [DemoConfig new];
    self.appID = [self field:@"AppID" text:config.appID];
    self.mediaID = [self field:@"MediaID" text:config.mediaID];
    self.environment = [[UISegmentedControl alloc] initWithItems:@[@"测试", @"正式"]];
    self.environment.selectedSegmentIndex = config.environment == ATFOEnvironmentTypeDevelopment ? 0 : 1;
    self.launch = [UISwitch new];
    self.launch.on = config.launchSplash;

    [self addRow:@"AppID" control:self.appID];
    [self addRow:@"MediaID" control:self.mediaID];
    [self addRow:@"环境" control:self.environment];
    [self addRow:@"冷启动开屏" control:self.launch];
    [self.content addArrangedSubview:[self button:@"保存设置" action:@selector(save)]];

    UILabel *hint = [UILabel new];
    hint.text = @"保存后请完全退出并重新启动应用，修改才会生效。";
    hint.font = [UIFont systemFontOfSize:14];
    hint.textColor = UIColor.secondaryLabelColor;
    hint.numberOfLines = 0;
    [self.content addArrangedSubview:hint];
    [self.content addArrangedSubview:[UIView new]];
}

- (void)addRow:(NSString *)title control:(UIControl *)control {
    UILabel *label = [UILabel new];
    label.text = title;
    [label.widthAnchor constraintGreaterThanOrEqualToConstant:96].active = YES;
    UIStackView *row = [self row:@[label, control]];
    row.alignment = UIStackViewAlignmentCenter;
    [row.heightAnchor constraintEqualToConstant:44].active = YES;
    [self.content addArrangedSubview:row];
}

- (void)save {
    [self.view endEditing:YES];
    DemoConfig *config = [DemoConfig new];
    config.appID = DemoTrim(self.appID.text);
    config.mediaID = DemoTrim(self.mediaID.text);
    BOOL valid = config.appID.length && config.mediaID.length;
    if (valid) {
        config.environment = self.environment.selectedSegmentIndex == 0
            ? ATFOEnvironmentTypeDevelopment : ATFOEnvironmentTypeProduction;
        config.launchSplash = self.launch.on;
        [config save];
    }
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:valid ? @"已保存" : @"请补全设置"
        message:valid ? @"完全退出并重启应用后生效。" : @"AppID 和 MediaID 不能为空。"
        preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"知道了" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end
