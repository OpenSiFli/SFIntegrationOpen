inhibit_all_warnings!
use_frameworks!

target 'SFIntegration' do
    platform :ios, '15.0'
    project 'SFIntegration.xcodeproj'
    pod 'Zip', '~> 2.1'
    pod 'SwiftProtobuf', '= 1.41.0'
    pod 'SnapKit', '~> 5.6.0'
    pod 'TZImagePickerController'
    pod 'Bugly'
    pod 'IQKeyboardManagerSwift'
    pod 'HandyJSON'
    pod 'Alamofire','~> 5.9.0'
    pod 'CocoaAsyncSocket'
    pod 'Tiercel'
    pod 'Regift'
    pod 'BRPickerView'
    pod 'HMSegmentedControl'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
      # SDK frameworks are built with library evolution and depend on these pods.
      if ['SwiftProtobuf', 'Zip'].include?(target.name)
        config.build_settings['BUILD_LIBRARY_FOR_DISTRIBUTION'] = 'YES'
      end
      # Xcode 27 Swift optimizer crashes compiling HandyJSON in whole-module mode.
      if target.name == 'HandyJSON'
        config.build_settings['SWIFT_COMPILATION_MODE'] = 'singlefile'
      end
    end
  end

  # Xcode 26+ SDK requires the preferredTimescale argument label.
  regift_path = File.join(installer.sandbox.root.to_s, 'Regift/Regift/Regift.swift')
  if File.exist?(regift_path)
    source = File.read(regift_path)
    patched = source
      .gsub('CMTimeMakeWithSeconds(seconds, Constants.TimeInterval)',
            'CMTimeMakeWithSeconds(seconds, preferredTimescale: Constants.TimeInterval)')
      .gsub('CMTimeMakeWithSeconds(Constants.Tolerance, Constants.TimeInterval)',
            'CMTimeMakeWithSeconds(Constants.Tolerance, preferredTimescale: Constants.TimeInterval)')
    if patched != source
      File.chmod(0644, regift_path)
      File.write(regift_path, patched)
    end
  end
end
