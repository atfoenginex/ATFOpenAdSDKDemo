[English](TopOn-Custom-Ad-Platform.md) ｜ **简体中文**

# TopOn 自定义广告平台接入说明

TopOn 把 ATFO 当成一个「自定义广告平台」：TopOn 按后台配置的类名创建适配器，适配器把加载、展示和回调转给 ATFO SDK。宿主侧的 TopOn 接入方式不变，不需要把 ATFO 配成聚合源。

## 1. 安装

```ruby
platform :ios, '13.0'
use_frameworks! :linkage => :static

target 'YourApp' do
  pod 'ATFOpenAdSDK', '1.4.0.5'
  pod 'ATFOTopOnADNAdapter', '1.4.0.5'
end
```

- 适配器依赖 `ATFOpenAdSDK ~> 1.4.0` 和 `TPNiOS >= 6.4.96, < 7.0`，`pod install` 会一起解析；宿主已经有 TopOn 时不要再引入其它版本。
- 适配器是静态 framework，链接参数保留 `-ObjC`。
- 适配器以 Swift 6 编译，需要支持 Swift 6 的 Xcode；最低 iOS 13.0。

## 2. TopOn 后台配置

在 TopOn 后台新建自定义广告平台，网络名称填 `ATFO`，再按下表填写参数。

### 2.1 应用维度参数

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `app_id` | 是 | ATFO 应用 ID |
| `media_id` | 是 | ATFO mediaId |
| `secret` | 是 | ATFO 密钥 |
| `environment` | 否 | `development` / `dev` / `staging` / `stage` / `test` 走开发环境；留空或其它值走生产环境 |

### 2.2 广告源参数

| 参数 | 必填 | 说明 |
| --- | --- | --- |
| `slot_id` | 是 | ATFO 广告位 ID |

### 2.3 广告源类名

| 广告类型 | 类名 |
| --- | --- |
| 开屏 | `ATFTopOnADNSplashAdapter` |
| 插屏 | `ATFTopOnADNInterstitialAdapter` |
| 激励视频 | `ATFTopOnADNRewardedVideoAdapter` |
| 信息流 | `ATFTopOnADNNativeAdapter` |

广告源版本填 `1.4.0.5`。初始化适配器 `ATFTopOnADNInitAdapter` 由基础适配器内部指定，不需要在后台填写。

## 3. 初始化

- TopOn 初始化时会走进初始化适配器：把 `app_id` / `media_id` / `secret` 写进 ATFO 的 `AdSDKConfiguration`（`environment` 决定环境），然后启动 ATFO SDK，并把初始化结果回调给 TopOn。
- 宿主如果自己也初始化 ATFO，参数要和 TopOn 后台保持一致，避免两套参数互相覆盖。
- 隐私合规按 TopOn 的要求在 TopOn 初始化前设置；使用 IDFA 时 `Info.plist` 需要 `NSUserTrackingUsageDescription`，并走 ATT 授权流程。

## 4. 价格与竞价

- 广告加载成功时，适配器读取 ATFO 的 `AdInfo.ecpm`（单位：分），通过 TopOn 的 C2S 出价回传，币种为人民币分。
- 瀑布流模式不要求出价，正常加载展示。
- `ecpm == 0` 表示当前没有有效出价，不是加载失败，不要当错误处理。

## 5. 广告行为

- 开屏、插屏、激励视频按 TopOn 的生命周期回调，加载/展示/点击/关闭都由 ATFO SDK 现有链路完成。
- 激励视频发奖以 ATFO 的 `atfo_rewardVideoDidReward(by:verify:)` 为准，播放完成走 `atfo_rewardVideoPlayFinished(by:error:)`；TopOn 传入的 `userId`、`mediaExtra` 会透传给 ATFO。
- 信息流只支持模板渲染（`nativeAdRenderType = .express`）：适配器把 ATFO 的模板 View 交给 TopOn 的原生广告对象，ATFO 信息流广告位按模板方式配置。

## 6. 常见问题

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 加载回调缺参数 | 后台 `app_id` / `media_id` / `secret` / `slot_id` 没填全 | 补齐参数 |
| 初始化失败 | ATFO 初始化参数不对，或宿主重复初始化 | 参数与 TopOn 后台保持一致 |
| 竞价一直失败 | `ecpm <= 0`，或广告位没有出价 | 确认广告位有出价；0 不是加载失败 |
| 信息流空白 | ATFO 信息流广告位不是模板渲染 | 换成模板渲染的广告位 |
| `No such module 'AnyThinkSDK'` | TopOn SDK 没装上 | `pod install` 确认 `TPNiOS` 已解析，不要手动删依赖 |
