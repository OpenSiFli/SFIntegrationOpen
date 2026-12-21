# SFIntegrationOpen

## 概述

SFIntegrationOpen 是思澈（SiFli）iOS SDK 的官方示例工程，用于演示如何通过 Swift Package Manager 与本地 SDK 集成 SiFli 设备能力，并给客户提供可运行的 UI 参考实现。

工程覆盖 OTA 固件升级、表盘资源推送、地图/视频投屏预览、GUIBuilder 表盘编辑、设备日志读取以及图像与视频处理等典型场景，开发者可参照各模块的界面与调用方式，快速接入 SiFli 设备功能。

## 首页功能与源码

点击下表中的功能名称，即可查看对应页面的源码。要了解首页如何组织这些入口，可从 [FirstVC.swift](SFIntegration/Modules/HomeModule/FirstVC/FirstVC.swift) 的 `populateNavItems` 方法开始，再查看 `openModule` 中的页面跳转逻辑。

| 首页分组 | 功能入口（源码） | 功能说明 | SDK文档 |
| --- | --- | --- | --- |
| OTA DFU | [OTA V3](SFIntegration/Modules/IntegratedOTAModule/OTAV3/OTAV3MainVC.swift) | 使用 V3 协议升级设备固件。 | [SDK文档](doc/sdk/ota_v3_ios.md) |
| OTA DFU | [OTA Nor Offline](SFIntegration/Modules/IntegratedOTAModule/OTANor/NorOTAMainVC/NorOfflineOTAMainVC.swift) | 使用离线包升级 NOR Flash 设备。 | |
| 视频预览 | [地图投屏](SFIntegration/Modules/PreviewVideo/ViewController/PreviewNavViewController.swift) | 将地图画面发送到设备预览。 | [SDK文档](doc/sdk/ota_v3_ios_preview_video.md) |
| 视频预览 | [视频投屏](SFIntegration/Modules/PreviewVideo/ViewController/PreviewVideoV3ViewController.swift) | 将视频画面发送到设备预览。 | [SDK文档](doc/sdk/ota_v3_ios_preview_video.md) |
| 视频预览 | [电子吧唧](SFIntegration/Modules/PreviewVideo/ViewController/PreviewBadageReadyViewController.swift) | 预览并发送电子徽章素材。 | [SDK文档](doc/sdk/ota_v3_ios_preview_video.md) |
| GUIBuilder | [表盘编辑](SFIntegration/Modules/GUIBuilder/ViewController/GUIBuildeViewController.swift) | 使用 GUIBuilderSDK 编辑表盘。 | |
| Read Log | [Reader](SFIntegration/Modules/ReaderModule/ViewController/SFReadLogViewController.swift) | 读取设备日志和诊断数据。 | |
| 图像处理 | [EZip Test](SFIntegration/Modules/EZip/ViewController/EZipTestViewController.swift) | 测试 EZip 图像压缩。 | |
| 视频处理 | [Convert Video To Strip Mp4](SFIntegration/Modules/Video/ConvertVideoViewController.swift) | 将视频转换为条带视频或单帧图片。 | [SDK文档](doc/sdk/SifliVideoSDK.md) |

如需查看手机端的应用日志，可从首页点击“查看日志”进入 [SFLogListViewController.swift](SFIntegration/Modules/HomeModule/Log/SFLogListViewController.swift)。
