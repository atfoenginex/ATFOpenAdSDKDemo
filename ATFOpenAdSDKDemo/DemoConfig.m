#import "DemoConfig.h"

NSString *DemoTrim(NSString *text) {
    return [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
}

NSString *DemoError(NSError *error) {
    if (!error) return @"错误码未知，SDK 未返回错误信息";
    NSString *message = error.localizedDescription;
    if (DemoConfig.hasSecret) {
        message = [message stringByReplacingOccurrencesOfString:DEMO_SECRET_KEY withString:@"***"];
    }
    return [NSString stringWithFormat:@"错误码 %ld，%@", (long)error.code, message];
}

@implementation DemoConfig

- (instancetype)init {
    if (self = [super init]) {
        NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
        [defaults registerDefaults:@{@"demo.app": DEMO_APP_ID, @"demo.media": DEMO_MEDIA_ID,
                                     @"demo.environment": @(DEMO_ENVIRONMENT), @"demo.launch": @YES}];
        _appID = [defaults stringForKey:@"demo.app"];
        _mediaID = [defaults stringForKey:@"demo.media"];
        _environment = [defaults integerForKey:@"demo.environment"];
        _launchSplash = [defaults boolForKey:@"demo.launch"];
    }
    return self;
}

- (void)save {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [defaults setObject:self.appID forKey:@"demo.app"];
    [defaults setObject:self.mediaID forKey:@"demo.media"];
    [defaults setInteger:self.environment forKey:@"demo.environment"];
    [defaults setBool:self.launchSplash forKey:@"demo.launch"];
}

+ (BOOL)hasSecret {
    NSString *key = DemoTrim(DEMO_SECRET_KEY);
    return key.length > 0 && ![key isEqualToString:@"YOUR_SECRET_KEY"];
}

+ (NSString *)slotForPage:(NSString *)page defaultID:(NSString *)defaultID {
    NSString *key = [@"demo.slot." stringByAppendingString:page];
    return [NSUserDefaults.standardUserDefaults stringForKey:key] ?: defaultID;
}

+ (void)saveSlot:(NSString *)slotID forPage:(NSString *)page {
    NSString *key = [@"demo.slot." stringByAppendingString:page];
    if (slotID) {
        [NSUserDefaults.standardUserDefaults setObject:slotID forKey:key];
    } else {
        [NSUserDefaults.standardUserDefaults removeObjectForKey:key];
    }
}

@end
