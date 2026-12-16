#import <UIKit/UIKit.h>
#import "DemoConfig.h"

FOUNDATION_EXPORT NSNotificationName const DemoInitializationFinished;

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong, readonly) DemoConfig *config;
@property (nonatomic, copy, readonly) NSString *result;
@property (nonatomic, readonly) BOOL ready;
+ (instancetype)current;
@end
