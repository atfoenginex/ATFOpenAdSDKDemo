# ATFOpenAdSDK for iOS

[中文](README.md)

Run the demo on a physical device with iOS 15 or later. The SDK integration is in Objective-C. The custom feed views use Swift. The default test app is 棕榈树 (Palm Tree), with bundle ID `com.atf.adsdk.demo`.

## Run in three steps

1. **Set the secret.** From the repository root, run `cp -n ATFOpenAdSDKDemo/DemoSecret.h.example ATFOpenAdSDKDemo/DemoSecret.h`. Replace the placeholder in the local `DemoSecret.h` with the secret for the test app. Git ignores this file. Leave it beside the source files and keep it out of the Xcode project and bundle resources.
2. **Install dependencies.** Run `pod install` from the repository root. This SDK build excludes eCPM. The [Podfile](Podfile) uses `pod 'ATFOpenAdSDK', '1.4.0.8'` for the SDK and `1.4.0.8` for the BeiZi, GDT, GroMore, MeiShu, Noah and Sigmob adapters. Baidu, QuMeng and Youku remain at `1.4.0.6`. For your own app, select the adapters you need and keep the relevant dependency fixes in `post_install`.
3. **Run the app.** Open `ATFOpenAdSDKDemo.xcworkspace` in Xcode. Choose the `ATFOpenAdSDKDemo` scheme and your device. Select your development team under Signing & Capabilities, keep automatic signing enabled and run. The demo attempts a cold-start splash by default. You can disable it in Settings (设置).

Wait for the home screen to show 初始化成功. On an ad page tap 加载 (Load), wait for the load callback, check 是否有效 (Is valid), then tap 展示 (Show). Closing a full-screen ad returns you to the page. Feed ads appear above the buttons. Tap 销毁 (Destroy) to remove one. Each page saves its own slot ID. 恢复默认 (Restore default) resets only that page. Cold-start and manual splash ads share a slot.

## Pages and public APIs

| Page | Source | Key calls |
| --- | --- | --- |
| Startup and home | [AppDelegate.m](ATFOpenAdSDKDemo/AppDelegate.m) · [ViewController.m](ATFOpenAdSDKDemo/ViewController.m) | `ATFOAdSDKConfiguration`, `ATFOAdSDKManager startWithCompletionHandler:` |
| Settings | [SettingsViewController.m](ATFOpenAdSDKDemo/SettingsViewController.m) | `NSUserDefaults`, applied on next launch |
| Cold-start splash | [LaunchSplashViewController.m](ATFOpenAdSDKDemo/LaunchSplashViewController.m) | `ATFOSplashAd`, `showSplashInRootViewController:`, callbacks logged on the home screen |
| Splash | [SplashViewController.m](ATFOpenAdSDKDemo/SplashViewController.m) | `ATFOSplashAd`, `showSplashInRootViewController:`, optional automatic display after loading |
| Interstitial | [InterstitialViewController.m](ATFOpenAdSDKDemo/InterstitialViewController.m) | `ATFOInterstitialAd`, `showInterstitialInRootViewController:` |
| Rewarded video | [RewardViewController.m](ATFOpenAdSDKDemo/RewardViewController.m) | `ATFORewardVideoAd`, `showRewardVideoAdFromRootViewController:`, `atfo_rewardVideoDidRewardBy:verify:` |
| Template feed | [FeedViewController.m](ATFOpenAdSDKDemo/FeedViewController.m) | `ATFOFeedAd`, `render`, attach `adView` in `atfo_feedRenderedBy:` |
| Custom feed | [NativeFeedViewController.m](ATFOpenAdSDKDemo/NativeFeedViewController.m) · [Card](ATFOpenAdSDKDemo/FeedSelfRenderView.swift) · [Video](ATFOpenAdSDKDemo/FeedVideoRenderView.swift) | `ATFOFeedAd`, `render`, bind assets and call `registerContainer:clickableViews:` in `atfo_feedBeginRenderBy:with:at:`, then `unregisterData` on cleanup |

## Copy the integration

Search each controller for “接入时照抄这段”. Import the SDK with `@import ATFOpenAdSDK;`. Keep the delegate protocol, ad properties and callbacks. Supply your own logging, container and state handling.

### Initialize once

From [AppDelegate.m](ATFOpenAdSDKDemo/AppDelegate.m). Handle the result in `didInitialize:error:` and load ads only after successful initialization.

```objc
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
```

### Load and show

From [InterstitialViewController.m](ATFOpenAdSDKDemo/InterstitialViewController.m). Adopt `ATFOAdInterstitialDelegate`, hold a strong reference to `ad` and use the Boolean `didRequestShow` to prevent duplicate presentations. Wait for `atfo_interstitialLoadedBy:with:` before showing. Clear the delegate and call `destroyAd` before reloading or leaving the page.

```objc
- (void)loadSlot:(NSString *)slotID {
    ATFOAdSlot *slot = [[ATFOAdSlot alloc] initWithSlotID:slotID AdType:ATFOpenSDKAdTypeInterstitial
                                                   adSize:self.view.window.bounds.size];
    self.ad = [[ATFOInterstitialAd alloc] initWithSlot:slot];
    self.ad.delegate = self;
    self.didRequestShow = NO;
    [self.ad loadAdData];
}
```

```objc
- (void)showAd {
    if (self.didRequestShow || !self.ad.isValid) {
        [self log:@"请先加载一条有效的广告"];
        return;
    }
    self.didRequestShow = YES;
    [self.ad showInterstitialInRootViewController:self];
}
```

### Handle the reward

From [RewardViewController.m](ATFOpenAdSDKDemo/RewardViewController.m). Check `verify` in the reward callback. Avoid granting a second reward on playback completion or close.

```objc
- (void)atfo_rewardVideoDidRewardBy:(ATFORewardVideoAd *)ad verify:(BOOL)verify {
    // 根据校验结果处理奖励，播放结束和关闭回调都不能作为发奖依据。
    [self log:[NSString stringWithFormat:@"atfo_rewardVideoDidRewardBy  verify=%@", verify ? @"YES" : @"NO"]];
}
```

## Use your own account

- Replace AppID, MediaID, environment and all five slots in [DemoConfig.h](ATFOpenAdSDKDemo/DemoConfig.h). Defaults are `102444`, `1788508686888` and `ATFOEnvironmentTypeDevelopment`. Use `ATFOEnvironmentTypeProduction` for production.
- Update the local `DemoSecret.h`, set the bundle identifier registered for your app in Xcode and rebuild. Settings never displays the secret.
- Saved account and environment settings override source defaults. Quit and relaunch to apply changes. Update or reset each saved slot after switching accounts.
- Check the URL scheme allowlist and network configuration in [Info.plist](ATFOpenAdSDKDemo/Info.plist) for your selected channels. The demo permits cleartext traffic for testing. Configure ATS for the resource domains your app uses.

## Troubleshooting

- **Missing secret (缺少密钥，见 README).** Check the file path, replace the placeholder and rebuild. You can browse the pages without a secret. The demo skips SDK initialization and ad requests.
- **Initialization failed.** Read the error code and message on the home screen. Check that the environment, AppID, MediaID, secret and bundle ID belong together. Check connectivity and restart the app.
- **No ad.** Start with the error code and message in the ad page log. Test slots do not guarantee fill. Check the app, environment and format, especially the two feed types. Reload if `isValid` returns `NO`.
- **Missing SDK or linker errors.** Run `pod install` again, open the `.xcworkspace`, check the SDK and adapter versions against the Podfile and select a physical device.

[MIT License](LICENSE)

## TopOn custom ad platform

Only SDK builds with eCPM support this adapter. Version 1.4.0.8 excludes it.

[TopOn custom ad platform](docs/TopOn-Custom-Ad-Platform.md)
