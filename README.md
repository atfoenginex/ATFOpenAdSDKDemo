**简体中文** ｜ [English](README_EN.md)

# ATFOpenAdSDK iOS Demo

ATFOpenAdSDK 的 iOS 示例工程与接入文档。本仓库同时包含可直接运行的 Demo App 与完整的 SDK 接入指南。

---

## 目录

- [1. 简介](#1-简介)
- [2. 环境要求](#2-环境要求)
- [3. 快速开始：运行 Demo](#3-快速开始运行-demo)
- [4. 集成到你的 App](#4-集成到你的-app)
- [5. SDK 初始化](#5-sdk-初始化)
- [6. 广告接入](#6-广告接入)
- [7. 权限与 Info.plist](#7-权限与-infoplist)
- [8. 日志与调试](#8-日志与调试)
- [9. 错误处理](#9-错误处理)
- [10. 常见问题](#10-常见问题)
- [English Version](README_EN.md)

---

## 1. 简介

ATFOpenAdSDK 是 ATF 提供的 iOS 广告 SDK，支持开屏、插屏、激励视频、信息流等广告类型，并可通过适配器接入多家三方广告源参与竞价。

本仓库提供：

- 可直接运行的 Demo 工程 `ATFOpenAdSDKDemo.xcworkspace`
- 覆盖全部广告类型的示例代码 `ATFOpenAdSDKDemo/`
- 集中管理演示参数的配置文件 `ATFOpenAdSDKDemo/DemoConfig.h`

Demo 内置以下广告能力示例：

| 广告类型 | 入口 | 说明 |
| --- | --- | --- |
| 开屏广告 | `SplashViewController` | 全屏开屏，支持自定义底部视图与跳过 |
| 插屏广告 | `InterstitialViewController` | 全屏插屏 |
| 激励视频 | `RewardViewController` | 支持播放完成与奖励回调 |
| 信息流（模板） | `FeedViewController` | SDK 模板渲染 |
| 信息流（自渲染） | `FeedViewSelfRenderController` | 媒体自定义渲染视图 |

> Demo 还提供自定义 User-Agent、开发/正式环境切换、广告有效性检查与日志面板等辅助能力。

## 2. 环境要求

| 项 | 要求 |
| --- | --- |
| Xcode | 15 及以上 |
| iOS | 15.0 及以上 |
| CocoaPods | 1.13 及以上 |
| 语言 | Objective-C / Swift 混编（Demo 使用 ObjC + Swift） |

## 3. 快速开始：运行 Demo

```bash
# 1. 克隆仓库
git clone git@github.com:atfoenginex/ATFOpenAdSDKDemo.git
cd ATFOpenAdSDKDemo

# 2. 替换演示参数（见下）
#    编辑 ATFOpenAdSDKDemo/DemoConfig.h，把所有 YOUR_* 占位符替换为真实值

# 3. 安装依赖
pod install

# 4. 打开 workspace 运行
open ATFOpenAdSDKDemo.xcworkspace
```

**必须先完成第 2 步。** 仓库内的 `DemoConfig.h` 只包含占位常量，未替换前 SDK 无法初始化，广告请求也不会返回。

`ATFOpenAdSDKDemo/DemoConfig.h` 需要替换的常量：

| 常量 | 说明 |
| --- | --- |
| `DEMO_APP_ID` | SDK App ID |
| `DEMO_MEDIA_ID` | SDK Media ID |
| `DEMO_SECRET_Key` | SDK Secret Key |
| `DEMO_SPLASH_SLOT_ID` | 开屏广告位 ID |
| `DEMO_INTERSTITIAL_SLOT_ID` | 插屏广告位 ID |
| `DEMO_REWARD_SLOT_ID` | 激励视频广告位 ID |
| `DEMO_FEED_SLOT_ID` | 信息流广告位 ID |
| `DEMO_FEED_SELFRENDER_SLOT_ID` | 信息流自渲染广告位 ID |

## 4. 集成到你的 App

### 4.1 配置 Podfile

依赖发布在公开 spec 仓库 [atfoenginex/atfo-specs](https://github.com/atfoenginex/atfo-specs)。

```ruby
source 'https://cdn.cocoapods.org/'
source 'https://github.com/atfoenginex/atfo-specs.git'

platform :ios, '15.0'
use_frameworks! :linkage => :static

target 'YourApp' do
  # ATF 广告 SDK 核心
  pod 'ATFOpenAdSDK', '1.4.0.5'

  # 三方广告适配器（按需引入）
  # pod 'ATFOAppLovinAdapter'  # 仅源码接入，尚未发布到 atfo-specs
  pod 'ATFOBaiduAdapter', '1.4.0.5'
  pod 'ATFOBeiZiAdapter', '1.4.0.5'
  pod 'ATFOGDTAdapter', '1.4.0.5'
  # pod 'ATFOGoogleAdMobAdapter'  # 仅源码接入，尚未发布到 atfo-specs
  pod 'ATFOGroMoreAdapter', '1.4.0.5'
  pod 'ATFOMeiShuAdapter', '1.4.0.5'
  pod 'ATFONoahAdapter', '1.4.0.5'
  pod 'ATFONoahAdapter/UTDID', '1.4.0.5'
  pod 'ATFOQuMengAdapter', '1.4.0.5'
  pod 'ATFOSigmobAdapter', '1.4.0.5'
  pod 'ATFOTopOnADNAdapter', '1.4.0.5'
  pod 'ATFOYoukuAdapter', '1.4.0.5'
end

post_install do |installer|
  # Xcode 26 起必须加：AFNetworking 4.0.1（三方广告 SDK 传递引入）引用了系统私有头 <netinet6/in6.h>，
  # 不去掉会报「Use of private header from outside its module」编译失败
  af_dir = File.join(installer.sandbox.pod_dir('AFNetworking'), 'AFNetworking')
  Dir.glob(File.join(af_dir, '**', '*.{h,m}')).each do |file|
    content = File.read(file)
    next unless content.include?('#import <netinet6/in6.h>')
    File.chmod(File.stat(file).mode | 0o200, file)
    File.write(file, content.gsub('#import <netinet6/in6.h>', ''))
  end

  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['ONLY_ACTIVE_ARCH'] = 'NO'
      config.build_settings['VALID_ARCHS'] = 'arm64'
      config.build_settings['OTHER_SWIFT_FLAGS'] = '$(inherited) -package-name atfopensdk'
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
    end
    if target.respond_to?(:product_type) and target.product_type == "com.apple.product-type.bundle"
      target.build_configurations.each do |config|
        config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
      end
    end
  end
end
```

执行：

```bash
pod install
```

**版本怎么选**：主 SDK 在 atfo-specs 上有两个版本，按商务约定二选一；**适配器一律用 1.4.0.5**。

| 主 SDK | 价格 | 说明 |
| --- | --- | --- |
| `ATFOpenAdSDK 1.4.0.5` | 带价格 | `ATFOAdInfo.ecpm`（分） |
| `ATFOpenAdSDK 1.4.0.2` | 不带价格 | 没有 `ecpm`，其他接口相同 |

不要用旧版适配器（本文以前列的 1.4.0.0、1.4.0.3）：它们是对着 1.4.0.0 主 SDK 编译的，podspec 虽然写的是 `~> 1.4.0`、`pod install` 能装上，但配 1.4.0.2 / 1.4.0.5 主 SDK 时链接失败，报 `Undefined symbols`：`AdapterDesc.adapterID`、`ATFOAdapterFactory`、`DispatchQueueManager.executeOnMainQueue` 等。

从 1.4.0.0 起，仓库不再提供 `ATFOFancyAdapter`，已有集成请从 Podfile 移除该适配器。`ATFOGroMoreAdapter` 使用 `Ads-CN/CSJMediation-Only`，不依赖 GroMore 直播组件。

### 4.2 引入头文件

Objective-C：

```objc
@import ATFOpenAdSDK;
// 或
#import <ATFOpenAdSDK/ATFOpenAdSDK.h>
```

Swift：

```swift
import ATFOpenAdSDK
```

### 4.3 Google AdMob 与 AppLovin MAX

1.3.3.0 新增 `ATFOGoogleAdMobAdapter` 与 `ATFOAppLovinAdapter`，安装方式如上；适配器通过 `+load` 自动注册，链接参数需保留 `-ObjC`。

- AdMob 支持开屏（App Open）、插屏、激励视频和信息流模板渲染，信息流要求服务端渲染方式为 `atfExpress`。
- AppLovin MAX 支持开屏（App Open）、插屏、激励视频和信息流自渲染，信息流广告位需配置为 `render_type = self`。
- 新增 Objective-C 公开属性 `NSString.applovinSourceID` 和 `NSString.admobSourceID`，当前值分别为 `applovin` 和 `admob_test`。服务端 `sdk_config_list` 的 `name` 与广告位 `ad_source` 必须使用相同值，否则适配器不会匹配。
- 两个适配器都支持 `sdk_options["ios_privacy"]` 下的 `idfa` 开关；还需要按各广告源要求补齐 `SKAdNetworkItems` 等 `Info.plist` 配置。

### 4.4 TopOn 自定义广告平台

安装 `ATFOTopOnADNAdapter` 后，在 TopOn 后台按「自定义广告平台」把 ATFO 接进来：

- 应用维度参数：`app_id` / `media_id` / `secret`（可选 `environment`）
- 广告源参数：`slot_id`（ATFO 广告位 ID）
- 广告源类名：开屏 `ATFTopOnADNSplashAdapter`、插屏 `ATFTopOnADNInterstitialAdapter`、激励视频 `ATFTopOnADNRewardedVideoAdapter`、信息流 `ATFTopOnADNNativeAdapter`，网络名 `ATFO`

参数取值、C2S 竞价与回调说明见 [TopOn 自定义广告平台接入说明](docs/TopOn-自定义广告平台接入说明.md)。

## 5. SDK 初始化

在 `application:didFinishLaunchingWithOptions:` 中完成初始化。

```objc
ATFOAdSDKConfiguration *config = [ATFOAdSDKConfiguration sharedConfiguration];
config.appID = @"YOUR_APP_ID";
config.mediaID = @"YOUR_MEDIA_ID";
config.secretKey = @"YOUR_SECRET_KEY";

// 开发环境会输出更完整的联调日志，上线请改为 ATFOEnvironmentTypeProduction
config.environmentType = ATFOEnvironmentTypeDevelopment;
[ATFOADLogSetting setATFOADOnLineLoggingEnabled:YES];

// 如已自行获取设备标识，可按需传入（不传则由 SDK 自行采集）
// config.customIDFA = @"your_idfa";
// config.curID = @"custom_cur_id";
// config.curIDVersion = @"custom_cur_version";
// config.lastID = @"custom_last_id";
// config.lastIDVersion = @"custom_last_version";

// 业务用户标识，用于埋点与激励查奖
// config.userID = @"your_user_id";

// 自定义 User-Agent（可选）
// config.customUserAgent = @"your_user_agent";

[ATFOAdSDKManager startWithCompletionHandler:^(BOOL success, NSError * _Nullable error) {
    if (success) {
        NSLog(@"ATF Open Ad SDK 初始化成功");
    } else {
        NSLog(@"ATF Open Ad SDK 初始化失败：%@", error.localizedDescription);
    }
}];
```

`ATFOAdSDKManager` 常用接口：

| 接口 | 说明 |
| --- | --- |
| `+ startWithCompletionHandler:` | 初始化 SDK，成功后才能请求广告 |
| `+ isInitialized` | 是否已初始化 |
| `+ getAvailableAdapterNames` | 当前已注册的适配器名称 |
| `+ clearLocalConfigs` | 清除本地缓存的配置 |

SDK 初始化成功后会在前台按 60 秒周期刷新远程 setting 配置；宿主无需额外启动定时任务。

## 6. 广告接入

所有广告类型都通过 `ATFOAdSlot` 描述广告位：

```objc
ATFOAdSlot *adSlot = [[ATFOAdSlot alloc] init];
adSlot.slotID = @"YOUR_SLOT_ID";                 // 广告位 ID
adSlot.adSize = CGSizeMake(width, height);       // 广告尺寸
adSlot.AdType = ATFOpenSDKAdTypeSplash;          // 广告类型
```

Swift 中 `slotID` 已改为非可选字符串，可继续先创建 `AdSlot()` 后赋值，或使用 `AdSlot(slotID:AdType:adSize:)` 初始化。

加载成功回调中的 `ATFOAdInfo` 通过只读属性 `adFirstCategory` 和 `adSecondCategory` 提供行业标签信息。优量汇分别回填一级、二级行业分类长 ID；从 1.4.0.1 起，API 广告分别回填平台统一行业 ID 和行业分类版本。其它渠道未提供对应信息时为 `nil`。

1.4.0.0 移除了开屏、插屏和信息流广告的旧无参回调，仅保留带广告对象的回调。Swift delegate 的失败回调参数已由 `NSError` 改为 `Error`；Objective-C 接入仍使用 `NSError`。

广告服务返回 `ext.preload_enable = true` 时，SDK 会在当前广告展示或信息流渲染后异步预加载同广告位的下一条广告，并在预加载完成后写入缓存池。该字段按广告位生效，默认关闭，宿主调用方式不变。

开屏、插屏和激励视频的服务端广告配置包含 `notice`，且素材提供标题和图标时，SDK 会自动展示 API 广告通知条。`notice.delay`、`notice.duration`、`notice.vibrate` 和 `notice.sound` 分别控制展示延时、自动关闭时长、震动和提示音；通知条点击或上滑会走广告交互与上报链路。

### 6.1 开屏广告

```objc
ATFOAdSlot *adSlot = [[ATFOAdSlot alloc] init];
adSlot.slotID = @"YOUR_SPLASH_SLOT_ID";
adSlot.adSize = CGSizeMake(UIScreen.mainScreen.bounds.size.width,
                           UIScreen.mainScreen.bounds.size.height - 120);
adSlot.AdType = ATFOpenSDKAdTypeSplash;

self.splashAd = [[ATFOSplashAd alloc] initWithSlot:adSlot];
self.splashAd.delegate = self;

// 可选：底部自定义视图
UIView *bottomView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, adSlot.adSize.width, 120)];
self.splashAd.customBottomView = bottomView;

self.splashAd.rootViewController = self;
[self.splashAd loadAdData];

// 加载成功后展示
[self.splashAd showSplashInRootViewController:self];

// 展示前可检查有效性
BOOL isValid = [self.splashAd isValid];
```

回调（`ATFOAdSplashDelegate`）：

```objc
- (void)atfo_splashLoadedBy:(ATFOSplashAd *)splashAd with:(ATFOAdInfo *)adInfo;
- (void)atfo_splashLoadFailedBy:(ATFOSplashAd *)splashAd with:(NSError *)error;
- (void)atfo_splashShowSuccessBy:(ATFOSplashAd *)splashAd;
- (void)atfo_splashShowFailedBy:(ATFOSplashAd *)splashAd with:(NSError *)error;
- (void)atfo_splashClickBy:(ATFOSplashAd *)splashAd;
- (void)atfo_splashCloseBy:(ATFOSplashAd *)splashAd;
```

### 6.2 插屏广告

```objc
ATFOAdSlot *adSlot = [[ATFOAdSlot alloc] init];
adSlot.slotID = @"YOUR_INTERSTITIAL_SLOT_ID";
adSlot.AdType = ATFOpenSDKAdTypeInterstitial;
adSlot.adSize = CGSizeMake(UIScreen.mainScreen.bounds.size.width,
                           UIScreen.mainScreen.bounds.size.height);

self.interstitialAd = [[ATFOInterstitialAd alloc] initWithSlot:adSlot];
self.interstitialAd.delegate = self;
[self.interstitialAd loadAdData];

// 展示
[self.interstitialAd showInterstitialInRootViewController:self];
```

回调（`ATFOAdInterstitialDelegate`）：

```objc
- (void)atfo_interstitialLoadedBy:(ATFOInterstitialAd *)interstitialAd with:(ATFOAdInfo *)adInfo;
- (void)atfo_interstitialLoadFailedBy:(ATFOInterstitialAd *)interstitialAd with:(NSError *)error;
- (void)atfo_interstitialShowSuccessBy:(ATFOInterstitialAd *)interstitialAd;
- (void)atfo_interstitialShowFailedBy:(ATFOInterstitialAd *)interstitialAd with:(NSError *)error;
- (void)atfo_interstitialClickBy:(ATFOInterstitialAd *)interstitialAd;
- (void)atfo_interstitialCloseBy:(ATFOInterstitialAd *)interstitialAd;
```

### 6.3 激励视频

```objc
ATFOAdSlot *adSlot = [[ATFOAdSlot alloc] init];
adSlot.slotID = @"YOUR_REWARD_SLOT_ID";
adSlot.AdType = ATFOpenSDKAdTypeRewardVideo;
adSlot.adSize = CGSizeMake(UIScreen.mainScreen.bounds.size.width,
                           UIScreen.mainScreen.bounds.size.height);

self.rewardAd = [[ATFORewardVideoAd alloc] initWithSlot:adSlot];
self.rewardAd.delegate = self;
self.rewardAd.userId = @"YOUR_USER_ID"; // 启用服务端奖励校验（SSV）时设置
[self.rewardAd loadAdData];

// 展示
[self.rewardAd showRewardVideoAdFromRootViewController:self];
```

回调（`ATFOAdRewardVideoDelegate`）：

```objc
- (void)atfo_rewardVideoLoadedBy:(ATFORewardVideoAd *)rewardVideoAd with:(ATFOAdInfo *)adInfo;
- (void)atfo_rewardVideoLoadFailedBy:(ATFORewardVideoAd *)rewardVideoAd with:(NSError *)error;
- (void)atfo_rewardVideoShowSuccessBy:(ATFORewardVideoAd *)rewardVideoAd;
- (void)atfo_rewardVideoShowFailedBy:(ATFORewardVideoAd *)rewardVideoAd with:(NSError *)error;
- (void)atfo_rewardVideoClickBy:(ATFORewardVideoAd *)rewardVideoAd;
- (void)atfo_rewardVideoCloseBy:(ATFORewardVideoAd *)rewardVideoAd;
- (void)atfo_rewardVideoPlayFinishedBy:(ATFORewardVideoAd *)rewardVideoAd
                                 error:(NSError *)error;
- (void)atfo_rewardVideoDidRewardBy:(ATFORewardVideoAd *)rewardVideoAd
                             verify:(BOOL)verify;
```

> 激励达到奖励条件后回调 `atfo_rewardVideoDidRewardBy:verify:`。`verify == YES` 表示服务端奖励校验（SSV）已通过；启用 SSV 的广告位应仅在 `verify == YES` 时发放奖励。
>
> 未启用 SSV 的广告位，`verify` 为 `NO`，由广告源自身确认奖励有效性。`userId` 会在请求广告时透传到 `imp.reward_context.user_key`，应在调用 `loadAdData` 前设置。
>
> `atfo_rewardVideoPlayFinishedBy:error:` 只表示视频播放完成或结束，可用于"已看完"的记录与展示，不代表奖励有效性。

### 6.4 信息流广告（SDK 模板渲染）

```objc
ATFOAdSlot *adSlot = [[ATFOAdSlot alloc] init];
adSlot.slotID = @"YOUR_FEED_SLOT_ID";
adSlot.AdType = ATFOpenSDKAdTypeFeed;
adSlot.adSize = CGSizeMake(width, height);

self.feedAd = [[ATFOFeedAd alloc] initWithSlot:adSlot];
self.feedAd.delegate = self;
self.feedAd.rootViewController = self;   // 用于广告跳转
[self.feedAd loadAdData];
```

加载成功后在回调里 `render`，渲染成功后从 `adView` 取广告视图放进自己的容器：

```objc
- (void)atfo_feedLoadedBy:(ATFOFeedAd *)feedAd with:(ATFOAdInfo *)adInfo {
    [feedAd render];
}

- (void)atfo_feedRenderedBy:(ATFOFeedAd *)feedAd {
    UIView *adView = feedAd.adView;   // 模板广告视图
    if (!adView) { return; }
    [self.adContainer addSubview:adView];
    // 按 adView.bounds 的高度布局容器（列表里就是更新 cell 高度）
}
```

回调（`ATFOAdFeedDelegate`）：

```objc
- (void)atfo_feedLoadedBy:(ATFOFeedAd *)feedAd with:(ATFOAdInfo *)adInfo;
- (void)atfo_feedLoadFailedBy:(ATFOFeedAd *)feedAd with:(NSError *)error;
- (void)atfo_feedRenderedBy:(ATFOFeedAd *)feedAd;
- (void)atfo_feedRenderFailBy:(ATFOFeedAd *)feedAd with:(NSError *)error;
- (void)atfo_feedClickBy:(ATFOFeedAd *)feedAd;
- (void)atfo_feedDidBecomeVisibleBy:(ATFOFeedAd *)feedAd;
- (void)atfo_feedDislikeCloseBy:(ATFOFeedAd *)feedAd;
```

### 6.5 信息流自渲染

自渲染信息流由媒体自行创建视图。SDK 通过 `atfo_feedBeginRenderBy:with:at:` 把素材对象与容器视图交给业务方：

```objc
- (void)atfo_feedBeginRenderBy:(ATFOFeedAd *)feedAd
                          with:(id<ATFOUnifiedNativeAdObject>)adObject
                            at:(UIView *)adView {
    // 用素材对象构建自定义视图
    FeedSelfRenderView *renderView = [FeedSelfRenderView viewWith:adObject];
    renderView.translatesAutoresizingMaskIntoConstraints = NO;
    [adView addSubview:renderView];

    [NSLayoutConstraint activateConstraints:@[
        [renderView.topAnchor constraintEqualToAnchor:adView.topAnchor],
        [renderView.leadingAnchor constraintEqualToAnchor:adView.leadingAnchor],
        [renderView.trailingAnchor constraintEqualToAnchor:adView.trailingAnchor],
        [renderView.bottomAnchor constraintEqualToAnchor:adView.bottomAnchor],
    ]];

    // 注册可点击区域与曝光容器
    [adObject registerContainer:adView clickableViews:@[renderView.actionButton]];

    // 填充数据
    [renderView configureWith:adObject];
}
```

`FeedSelfRenderView` 是接入方自己的视图。素材对象 `id<ATFOUnifiedNativeAdObject>` 常用字段：

| 字段 | 说明 |
| --- | --- |
| `title` / `desc` | 标题、描述 |
| `imageUrl` / `imageWidth` / `imageHeight` | 主图地址和尺寸（注意是 `imageUrl`，不是 `imageURL`） |
| `iconUrl` | 图标地址 |
| `atfoAdButtonText` | 按钮文案，可能为空，为空时宿主自己写（如「查看详情」） |
| `mediaView` | 视频素材的播放视图，非空时放进卡片 |
| `adLogoView` / `adLogoImageURL` | 广告标识，需展示 |

### 6.6 清除广告位缓存（1.3.2.0 新增）

`ATFOAdSlot` 支持按广告位丢弃内存缓存池中已加载、待展示的广告，下次请求该广告位时会重新拉取：

```objc
// 丢弃 YOUR_SLOT_ID 已缓存的待展示广告，下次 load 会重新请求
[ATFOAdSlot clearCacheWithSlotID:@"YOUR_SLOT_ID"];
```

> 1.3.2.0 其他变更：`ATFOAdVideoInfo` 改为 Swift 实现（类名、`videoURL` / `videoDuration` 属性与 `initWithURL:duration:` 均不变）；`NSString` 上的 `apiSourceID`、`toutiaoSourceID`、`kuaishouSourceID`、`fanweiSourceID` 已下线。

## 7. 权限与 Info.plist

Demo 的 `Info.plist` 已包含以下配置，接入时请按需同步到你的工程。

### 7.1 定位权限

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>需要访问您的位置，以便为您提供更精准的广告推荐服务。</string>
```

### 7.2 广告追踪（ATT）

```xml
<key>NSUserTrackingUsageDescription</key>
<string>请选择允许</string>
```

### 7.3 跳转白名单

广告点击可能需要唤起三方 App，需在 `LSApplicationQueriesSchemes` 中声明对应 scheme：

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>tmall</string>
    <string>baiduboxlite</string>
    <string>meituanwaimai</string>
    <!-- 其余按需补充 -->
</array>
```

### 7.4 ATS

广告素材与落地页可能使用 HTTP，Demo 开启了 `NSAllowsArbitraryLoads`：

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

## 8. 日志与调试

```objc
// 开启在线日志
[ATFOADLogSetting setATFOADOnLineLoggingEnabled:YES];

// 开发环境会输出更完整的联调日志
config.environmentType = ATFOEnvironmentTypeDevelopment;
```

Demo 在 `DemoConfig.h` 中提供了日志相关开关：

| 开关 | 说明 |
| --- | --- |
| `DEMO_ENABLE_VERBOSE_LOG` | 是否把广告回调同步输出到控制台 |
| `DEMO_TEST_MODE` | 是否在日志面板输出配置信息 |

## 9. 错误处理

广告加载与展示失败会通过 delegate 的 `NSError` 回调返回，示例：

```objc
- (void)atfo_splashLoadFailedBy:(ATFOSplashAd *)splashAd with:(NSError *)error {
    NSLog(@"开屏广告加载失败：code=%ld, %@", (long)error.code, error.localizedDescription);
}
```

排查建议：

1. 确认 SDK 已初始化成功（`ATFOAdSDKManager.isInitialized`）。
2. 确认 `DemoConfig.h` 中的参数已替换为真实值，且广告位 ID 与广告类型匹配。
3. 确认设备网络正常，且广告位已在后台开启。
4. 打开详细日志观察请求与回调链路。

## 10. 常见问题

**Q：`pod install` 找不到 ATFOpenAdSDK？**
A：确认 Podfile 中已加入 `source 'https://github.com/atfoenginex/atfo-specs.git'`，并执行 `pod repo update`。

**Q：集成后编译报符号冲突或找不到头文件？**
A：确认 `use_frameworks! :linkage => :static` 已开启，且 `post_install` 中的 `OTHER_SWIFT_FLAGS` 与部署目标配置已同步。

**Q：广告请求一直返回无填充？**
A：确认 AppID / MediaID / SecretKey / 广告位 ID 均为真实值，且广告位与 `AdType` 匹配。

**Q：开屏广告底部区域显示异常？**
A：`adSize` 的高度需预留底部自定义视图高度，Demo 中为屏幕高度减去 120。

---

## License

[LICENSE](LICENSE)
