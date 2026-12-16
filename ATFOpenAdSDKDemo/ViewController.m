#import "ViewController.h"
#import "AppDelegate.h"
#import "DemoAdPage.h"

@interface ViewController ()
@property (nonatomic, strong) UILabel *status;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"ATF 广告示例";
    self.navigationItem.backButtonTitle = @"返回";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"设置"
        style:UIBarButtonItemStylePlain target:self action:@selector(settings)];

    self.status = [UILabel new];
    self.status.numberOfLines = 0;
    self.status.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    [self.content addArrangedSubview:self.status];
    [self.content addArrangedSubview:[self button:@"开屏" action:@selector(splash)]];
    [self.content addArrangedSubview:[self button:@"插屏" action:@selector(interstitial)]];
    [self.content addArrangedSubview:[self button:@"激励视频" action:@selector(reward)]];
    [self.content addArrangedSubview:[self button:@"信息流（模板）" action:@selector(feed)]];
    [self.content addArrangedSubview:[self button:@"信息流（自渲染）" action:@selector(nativeFeed)]];
    [self addLogArea];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(updateStatus:)
                                              name:DemoInitializationFinished object:nil];
    [self updateStatus:nil];
}

- (void)updateStatus:(NSNotification *)notification {
    AppDelegate *app = AppDelegate.current;
    NSString *version = [NSBundle.mainBundle objectForInfoDictionaryKey:@"DemoSDKVersion"];
    NSString *environment = app.config.environment == ATFOEnvironmentTypeDevelopment ? @"测试" : @"正式";
    NSString *result = app.result ?: @"初始化中…";
    self.status.text = [NSString stringWithFormat:@"SDK 版本  %@\nAppID  %@     环境  %@\n%@",
                        version, app.config.appID, environment, result];
    if (DemoConfig.hasSecret && app.result) {
        [self log:[@"startWithCompletionHandler  " stringByAppendingString:result]];
    } else {
        [self log:result];
    }
}

- (void)settings { [self.navigationController pushViewController:[SettingsViewController new] animated:YES]; }
- (void)splash { [self.navigationController pushViewController:[SplashViewController new] animated:YES]; }
- (void)interstitial { [self.navigationController pushViewController:[InterstitialViewController new] animated:YES]; }
- (void)reward { [self.navigationController pushViewController:[RewardViewController new] animated:YES]; }
- (void)feed { [self.navigationController pushViewController:[FeedViewController new] animated:YES]; }
- (void)nativeFeed { [self.navigationController pushViewController:[NativeFeedViewController new] animated:YES]; }

@end
