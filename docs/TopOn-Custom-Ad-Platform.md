**English** ｜ [简体中文](TopOn-自定义广告平台接入说明.md)

# TopOn Custom Ad Platform Integration Guide

TopOn treats ATFO as a custom ad platform: TopOn creates the adapter from the class names configured in its dashboard, and the adapter forwards loading, presentation and callbacks to the ATFO SDK. Your TopOn integration stays the same; ATFO does not need to be configured as an aggregation source.

## 1. Installation

```ruby
platform :ios, '13.0'
use_frameworks! :linkage => :static

target 'YourApp' do
  pod 'ATFOpenAdSDK', '1.4.0.5'
  pod 'ATFOTopOnADNAdapter', '1.4.0.5'
end
```

- The adapter depends on `ATFOpenAdSDK ~> 1.4.0` and `TPNiOS >= 6.4.96, < 7.0`; `pod install` resolves both. If you already ship TopOn, do not add another TopOn version.
- The adapter is a static framework, so keep `-ObjC` in the linker flags.
- The adapter is built with Swift 6 and requires an Xcode that supports Swift 6. The minimum deployment target is iOS 13.0.

## 2. TopOn Dashboard Configuration

Create a custom ad platform in the TopOn dashboard, set the network name to `ATFO`, then fill in the parameters below.

### 2.1 App-Level Parameters

| Parameter | Required | Description |
| --- | --- | --- |
| `app_id` | Yes | ATFO app ID |
| `media_id` | Yes | ATFO mediaId |
| `secret` | Yes | ATFO secret key |
| `environment` | No | `development` / `dev` / `staging` / `stage` / `test` use the development environment; empty or any other value uses production |

### 2.2 Ad-Source Parameters

| Parameter | Required | Description |
| --- | --- | --- |
| `slot_id` | Yes | ATFO ad slot ID |

### 2.3 Ad-Source Class Names

| Ad format | Class name |
| --- | --- |
| Splash | `ATFTopOnADNSplashAdapter` |
| Interstitial | `ATFTopOnADNInterstitialAdapter` |
| Rewarded video | `ATFTopOnADNRewardedVideoAdapter` |
| Feed | `ATFTopOnADNNativeAdapter` |

Use `1.4.0.5` as the ad-source version. The initialization adapter `ATFTopOnADNInitAdapter` is declared by the base adapter and does not need to be entered in the dashboard.

## 3. Initialization

- During TopOn initialization the init adapter writes `app_id` / `media_id` / `secret` into ATFO's `AdSDKConfiguration` (`environment` selects the environment), starts the ATFO SDK and reports the result back to TopOn.
- If your app also initializes ATFO itself, use the same parameters as the TopOn dashboard so the two configurations do not overwrite each other.
- Configure privacy compliance before TopOn initialization. When IDFA is used, `Info.plist` needs `NSUserTrackingUsageDescription` and the app must request ATT authorization.

## 4. Price and Bidding

- When an ad loads successfully, the adapter reads ATFO's `AdInfo.ecpm` (in cents) and reports it to TopOn as a C2S bid in CNY cents.
- Waterfall mode does not require a bid and loads normally.
- `ecpm == 0` means there is no valid bid right now; it is not a load failure and must not be treated as an error.

## 5. Ad Behavior

- Splash, interstitial and rewarded video follow the TopOn lifecycle callbacks; loading, presentation, clicks and dismissal are all handled by the existing ATFO SDK flows.
- Rewarded video grants a reward based on ATFO's `atfo_rewardVideoDidReward(by:verify:)`; playback completion goes through `atfo_rewardVideoPlayFinished(by:error:)`. TopOn's `userId` and `mediaExtra` are forwarded to ATFO.
- Feed ads support template rendering only (`nativeAdRenderType = .express`): the adapter hands ATFO's template view to TopOn's native ad object, so configure ATFO feed slots for template rendering.

## 6. FAQ

| Symptom | Cause | Fix |
| --- | --- | --- |
| Missing parameters in load callbacks | `app_id` / `media_id` / `secret` / `slot_id` not fully configured | Fill in all parameters |
| Initialization fails | Wrong ATFO parameters, or the app initializes ATFO twice | Keep parameters identical to the TopOn dashboard |
| Bidding always fails | `ecpm <= 0`, or the ad slot has no bid | Make sure the slot has bids; 0 is not a load failure |
| Feed ad is blank | The ATFO feed slot is not configured for template rendering | Use a template-rendered ad slot |
| `No such module 'AnyThinkSDK'` | The TopOn SDK was not installed | Run `pod install` and confirm `TPNiOS` resolved; do not remove the dependency manually |
