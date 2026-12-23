# ATFOpenAdSDK iOS 接入示例

[English](README_EN.md)

用 iOS 15 或更高版本的真机运行。示例使用 Objective-C 接入 SDK，用 Swift 展示信息流自渲染素材。默认使用测试应用「棕榈树」，Bundle ID 为 `com.atf.adsdk.demo`。

## 三步跑起来

1. **填写密钥**。在仓库根目录执行 `cp -n ATFOpenAdSDKDemo/DemoSecret.h.example ATFOpenAdSDKDemo/DemoSecret.h`。打开本地的 `DemoSecret.h`，把占位内容替换成与测试应用匹配的密钥。该文件已被 Git 忽略，留在源码同目录即可，无需加入 Xcode 工程或资源包。
2. **安装依赖**。在仓库根目录执行 `pod install`。本版主 SDK 不带 eCPM。[Podfile](Podfile) 中主 SDK 使用 `pod 'ATFOpenAdSDK', '1.4.0.8'`，BeiZi、GDT、GroMore、MeiShu、Noah、Sigmob 适配器使用 `1.4.0.8`，Baidu、QuMeng、Youku 保留在 `1.4.0.6`。集成到自己的工程时按需选用适配器，并保留对应依赖需要的 `post_install` 处理。
3. **运行**。用 Xcode 打开 `ATFOpenAdSDKDemo.xcworkspace`，选择 `ATFOpenAdSDKDemo` 和真机，在 Signing & Capabilities 中选择自己的开发团队，保持自动签名，点击运行。默认会尝试一次冷启动开屏，可在首页「设置」中关闭。

先确认首页显示「初始化成功」。进入广告页，点「加载」，看到加载成功回调后点「是否有效」，有效时点「展示」。全屏广告关闭后回到当前页面。信息流会在按钮上方显示，点「销毁」可移除。每个页面自动保存各自的广告位 ID，「恢复默认」只重置当前页。冷启动和手动开屏共用开屏广告位。

## 页面与公开 API

| 入口 | 源码 | 关键调用 |
| --- | --- | --- |
| 首页与初始化 | [AppDelegate.m](ATFOpenAdSDKDemo/AppDelegate.m) · [ViewController.m](ATFOpenAdSDKDemo/ViewController.m) | `ATFOAdSDKConfiguration`、`ATFOAdSDKManager startWithCompletionHandler:` |
| 设置 | [SettingsViewController.m](ATFOpenAdSDKDemo/SettingsViewController.m) | 用 `NSUserDefaults` 保存，下次启动读取 |
| 冷启动开屏 | [LaunchSplashViewController.m](ATFOpenAdSDKDemo/LaunchSplashViewController.m) | `ATFOSplashAd`、`showSplashInRootViewController:`，回调写入首页日志 |
| 开屏 | [SplashViewController.m](ATFOpenAdSDKDemo/SplashViewController.m) | `ATFOSplashAd`、`showSplashInRootViewController:`，支持加载后自动展示 |
| 插屏 | [InterstitialViewController.m](ATFOpenAdSDKDemo/InterstitialViewController.m) | `ATFOInterstitialAd`、`showInterstitialInRootViewController:` |
| 激励视频 | [RewardViewController.m](ATFOpenAdSDKDemo/RewardViewController.m) | `ATFORewardVideoAd`、`showRewardVideoAdFromRootViewController:`、`atfo_rewardVideoDidRewardBy:verify:` |
| 信息流（模板） | [FeedViewController.m](ATFOpenAdSDKDemo/FeedViewController.m) | `ATFOFeedAd`、`render`，在 `atfo_feedRenderedBy:` 中添加 `adView` |
| 信息流（自渲染） | [NativeFeedViewController.m](ATFOpenAdSDKDemo/NativeFeedViewController.m) · [素材视图](ATFOpenAdSDKDemo/FeedSelfRenderView.swift) · [视频](ATFOpenAdSDKDemo/FeedVideoRenderView.swift) | `ATFOFeedAd`、`render`，在 `atfo_feedBeginRenderBy:with:at:` 中绑定素材并调用 `registerContainer:clickableViews:`，清理时调用 `unregisterData` |

## 从示例复制接入代码

在对应控制器里搜索「接入时照抄这段」。使用 `@import ATFOpenAdSDK;` 导入模块，保留对应的代理协议、广告属性和回调，将示例的日志、容器和状态通知换成自己页面的实现。

### 初始化

取自 [AppDelegate.m](ATFOpenAdSDKDemo/AppDelegate.m)。启动时配置一次，在 `didInitialize:error:` 里处理结果，成功后再加载广告。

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

### 加载与展示

取自 [InterstitialViewController.m](ATFOpenAdSDKDemo/InterstitialViewController.m)。控制器遵循 `ATFOAdInterstitialDelegate`，用强引用保存 `ad`，用布尔值 `didRequestShow` 防止重复展示。收到 `atfo_interstitialLoadedBy:with:` 后再尝试展示。重新加载或离开页面时清空代理并调用 `destroyAd`。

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

### 激励结果

取自 [RewardViewController.m](ATFOpenAdSDKDemo/RewardViewController.m)。在奖励回调里检查 `verify`，避免在播放结束或关闭时重复发奖。

```objc
- (void)atfo_rewardVideoDidRewardBy:(ATFORewardVideoAd *)ad verify:(BOOL)verify {
    // 根据校验结果处理奖励，播放结束和关闭回调都不能作为发奖依据。
    [self log:[NSString stringWithFormat:@"atfo_rewardVideoDidRewardBy  verify=%@", verify ? @"YES" : @"NO"]];
}
```

## 换成自己的账号

- 在 [DemoConfig.h](ATFOpenAdSDKDemo/DemoConfig.h) 中替换 AppID、MediaID、环境和五个广告位。默认 AppID 为 `102444`，MediaID 为 `1788508686888`，环境为 `ATFOEnvironmentTypeDevelopment`。正式环境使用 `ATFOEnvironmentTypeProduction`。
- 同时更新本机 `DemoSecret.h`，在 Xcode 中将 Bundle Identifier 改为该应用登记的标识并重新编译。密钥不会显示在设置页。
- 「设置」中保存的账号和环境优先于代码默认值。修改后请完全退出再启动。各广告页保存的广告位会继续使用，换账号后请分别更新或恢复默认。
- 自己的应用请按所用渠道核对 [Info.plist](ATFOpenAdSDKDemo/Info.plist) 中的跳转白名单和网络配置。Demo 允许明文请求用于测试，正式接入请按实际资源域名配置 ATS。

## 常见问题

- **缺少密钥，见 README**。检查文件名和路径，确认已替换占位内容，然后重新编译。未填写密钥时仍可打开页面，Demo 会跳过初始化和广告请求。
- **初始化失败**。先看首页的错误码和错误信息，再核对环境、AppID、MediaID、密钥及 Bundle ID 是否属于同一应用，检查网络并确认已重启。
- **没广告**。先看广告页日志中失败回调的错误码和错误信息。测试广告位不保证一直有填充。确认广告位与应用、环境和广告形态匹配，尤其要区分模板与自渲染。若 `isValid` 为 `NO`，请重新加载。
- **找不到 SDK 或无法链接**。重新执行 `pod install`，通过 `.xcworkspace` 打开，对照 Podfile 分别核对主 SDK 和适配器版本，并选择真机目标。

[MIT 许可证](LICENSE)

## TopOn 自定义广告平台

该适配器仅支持带 eCPM 的主 SDK，1.4.0.8 不包含该适配器。

[TopOn 自定义广告平台](docs/TopOn-自定义广告平台接入说明.md)
