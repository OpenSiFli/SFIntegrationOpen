# SFIntegrationOpen

SFIntegration 的 UI 部分开源工程，作为使用 Sifli framework 的参考示例。

## 依赖说明

- 已通过 Swift Package Manager 引入的 framework 会在打开工程时自动解析。
- 未通过 Swift Package Manager 发布的 framework 位于 `SDK/` 目录，仅包含真机（arm64）版本。
- 其他第三方依赖通过 CocoaPods 管理，见 `Podfile`。

## 编译运行

```bash
pod install
open SFIntegration.xcworkspace
```

使用 Xcode 打开 `SFIntegration.xcworkspace`，选择真机设备并配置签名后运行即可。
