#import <UIKit/UIKit.h>
#import "DemoConfig.h"

// Demo 的页面布局和日志，不依赖 SDK 的工具类。
@interface DemoPage : UIViewController <UITextFieldDelegate>
@property (nonatomic, strong, readonly) UIStackView *content;
- (UIButton *)button:(NSString *)title action:(SEL)action;
- (UITextField *)field:(NSString *)placeholder text:(NSString *)text;
- (UIStackView *)row:(NSArray<UIView *> *)views;
- (void)addLogArea;
- (void)log:(NSString *)message;
- (void)logError:(NSError *)error callback:(NSString *)callback;
@end

@interface SettingsViewController : DemoPage
@end
