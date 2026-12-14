# ATFOpenAdSDKDemo
#
# 依赖来自公开 CocoaPods spec 仓库：
#   - https://github.com/atfoenginex/atfo-specs
#   - https://cdn.cocoapods.org

source 'https://cdn.cocoapods.org/'
source 'https://github.com/atfoenginex/atfo-specs.git'

platform :ios, '15.0'

inhibit_all_warnings!
workspace 'ATFOpenAdSDKDemo.xcworkspace'
project 'ATFOpenAdSDKDemo'
use_frameworks! :linkage => :static

target 'ATFOpenAdSDKDemo' do
  # 基础 UI 依赖
  pod 'Masonry'
  pod 'SDWebImage'

  # ATF 广告 SDK 核心
  pod 'ATFOpenAdSDK', '1.4.0.5'

  # 三方广告适配器（按需增删）。适配器一律 1.4.0.5，旧版适配器配 1.4.0.2/1.4.0.5 主 SDK 链接失败
  pod 'ATFOBaiduAdapter', '1.4.0.5'
  pod 'ATFOBeiZiAdapter', '1.4.0.5'
  pod 'ATFOGDTAdapter', '1.4.0.5'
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
