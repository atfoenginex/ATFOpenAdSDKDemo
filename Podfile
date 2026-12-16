# ATFOpenAdSDKDemo
#
# 依赖来自公开 CocoaPods spec 仓库：
#   - https://github.com/atfoenginex/atfo-specs
#   - https://cdn.cocoapods.org

atfo_version = '1.4.0.5'

source 'https://cdn.cocoapods.org/'
source 'https://github.com/atfoenginex/atfo-specs.git'

platform :ios, '15.0'

inhibit_all_warnings!
workspace 'ATFOpenAdSDKDemo.xcworkspace'
project 'ATFOpenAdSDKDemo'
use_frameworks! :linkage => :static

target 'ATFOpenAdSDKDemo' do
  # ATF 广告 SDK 核心
  pod 'ATFOpenAdSDK', atfo_version

  # 三方广告适配器（按需增删），与主 SDK 保持同一版本。
  pod 'ATFOBaiduAdapter', atfo_version
  pod 'ATFOBeiZiAdapter', atfo_version
  pod 'ATFOGDTAdapter', atfo_version
  pod 'ATFOGroMoreAdapter', atfo_version
  pod 'ATFOMeiShuAdapter', atfo_version
  pod 'ATFONoahAdapter', atfo_version
  pod 'ATFONoahAdapter/UTDID', atfo_version
  pod 'ATFOQuMengAdapter', atfo_version
  pod 'ATFOSigmobAdapter', atfo_version
  pod 'ATFOTopOnADNAdapter', atfo_version
  pod 'ATFOYoukuAdapter', atfo_version
end

post_install do |installer|
  # 首页从 Info.plist 读取安装版本，无需在源码里再维护一份。
  installer.aggregate_targets.each do |target|
    target.xcconfigs.each do |name, config|
      config.attributes['ATFO_SDK_VERSION'] = atfo_version
      config.save_as(target.xcconfig_path(name))
    end
  end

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
