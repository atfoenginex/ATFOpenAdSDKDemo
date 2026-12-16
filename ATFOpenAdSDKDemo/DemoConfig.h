#import <Foundation/Foundation.h>
@import ATFOpenAdSDK;

#if __has_include("DemoSecret.h")
#import "DemoSecret.h"
#endif
#ifndef DEMO_SECRET_KEY
// 兼容旧版 Demo 的本地头文件。
#ifdef DEMO_SECRET_Key
#define DEMO_SECRET_KEY DEMO_SECRET_Key
#else
#define DEMO_SECRET_KEY @"YOUR_SECRET_KEY"
#endif
#endif

// 换账号时，替换下面的应用参数、环境和五个广告位。
#define DEMO_APP_ID @"102444"
#define DEMO_MEDIA_ID @"1788508686888"
#define DEMO_ENVIRONMENT ATFOEnvironmentTypeDevelopment

#define DEMO_SPLASH_SLOT_ID @"3HR58D67"
#define DEMO_INTERSTITIAL_SLOT_ID @"566T8AXB"
#define DEMO_REWARD_SLOT_ID @"29XE26LE"
#define DEMO_FEED_SLOT_ID @"5PG8AECA"
#define DEMO_NATIVE_SLOT_ID @"2Q2WLLWL"

@interface DemoConfig : NSObject
@property (nonatomic, copy) NSString *appID;
@property (nonatomic, copy) NSString *mediaID;
@property (nonatomic) ATFOEnvironmentType environment;
@property (nonatomic) BOOL launchSplash;
- (void)save;
+ (BOOL)hasSecret;
+ (NSString *)slotForPage:(NSString *)page defaultID:(NSString *)defaultID;
+ (void)saveSlot:(NSString *)slotID forPage:(NSString *)page;
@end

FOUNDATION_EXPORT NSString *DemoError(NSError *error);
FOUNDATION_EXPORT NSString *DemoTrim(NSString *text);
