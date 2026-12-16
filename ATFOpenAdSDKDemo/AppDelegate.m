#import "AppDelegate.h"

NSNotificationName const DemoInitializationFinished = @"DemoInitializationFinished";

@implementation AppDelegate

+ (instancetype)current {
    return (AppDelegate *)UIApplication.sharedApplication.delegate;
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options {
    // 本次进程使用同一份配置，设置页保存的修改下次启动再读。
    _config = [DemoConfig new];
    if (!DemoConfig.hasSecret) {
        _result = @"初始化失败，缺少密钥，见 README";
        return YES;
    }

    [self startSDKWithAppID:self.config.appID mediaID:self.config.mediaID
                 secretKey:DEMO_SECRET_KEY environment:self.config.environment];
    return YES;
}

// 接入时照抄这段：应用启动时配置一次，初始化成功后再请求广告。
- (void)startSDKWithAppID:(NSString *)appID mediaID:(NSString *)mediaID
                secretKey:(NSString *)secretKey environment:(ATFOEnvironmentType)environment {
    ATFOAdSDKConfiguration *config = [ATFOAdSDKConfiguration sharedConfiguration];
    config.appID = appID;
    config.mediaID = mediaID;
    config.secretKey = secretKey;
    config.environmentType = environment;
    [ATFOAdSDKManager startWithCompletionHandler:^(BOOL success, NSError *error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            // 在这里通知自己的业务页面初始化结果。
            [self didInitialize:success error:error];
        });
    }];
}
// 接入示例结束

- (void)didInitialize:(BOOL)success error:(NSError *)error {
    _ready = success;
    _result = success ? @"初始化成功" : [@"初始化失败，" stringByAppendingString:DemoError(error)];
    [NSNotificationCenter.defaultCenter postNotificationName:DemoInitializationFinished object:self];
}

@end
