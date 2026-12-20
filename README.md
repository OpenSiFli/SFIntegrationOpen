# SFIntegrationOpen

## 概述

SFIntegrationOpen 是思澈（SiFli）iOS SDK 的官方示例工程，用于演示如何通过 Swift Package Manager 与本地 SDK 集成 SiFli 设备能力，并给客户提供可运行的 UI 参考实现。

工程覆盖 OTA 固件升级、表盘资源推送、地图/视频投屏预览、GUIBuilder 表盘编辑、设备日志读取以及图像与视频处理等典型场景，开发者可参照各模块的界面与调用方式，快速接入 SiFli 设备功能。

## 首页功能

首页由 [FirstVC.swift](SFIntegration/Modules/HomeModule/FirstVC/FirstVC.swift) 实现，包含顶部的设备与传输设置区，以及下方的模块入口列表。

顶部区域提供以下操作：

- 显示当前 App 版本号，点击“查看日志”进入 [SFLogListViewController.swift](SFIntegration/Modules/HomeModule/Log/SFLogListViewController.swift)。
- 点击“选择设备”打开 [GeneralOTASearchVC.swift](SFIntegration/Modules/IntegratedOTAModule/Common/GeneralOTASearchVC.swift)，搜索并选择目标蓝牙设备。
- 点击“切换模式”选择 BLE、Socket Server 或 Socket Client 传输模式。
- 打开“Legacy Module”开关后，列表会额外显示旧版协议及旧模块入口。

### 默认显示的模块

| 分组 | 功能入口 | 简介 | ViewController 源码 |
| --- | --- | --- | --- |
| OTA DFU | OTA V3 | 使用 V3 协议升级设备固件 | [OTAV3MainVC.swift](SFIntegration/Modules/IntegratedOTAModule/OTAV3/OTAV3MainVC.swift) |
| OTA DFU | OTA Nor Offline | 使用离线包升级 NOR Flash 设备 | [NorOfflineOTAMainVC.swift](SFIntegration/Modules/IntegratedOTAModule/OTANor/NorOTAMainVC/NorOfflineOTAMainVC.swift) |
| 视频预览 | 地图投屏 | 将地图画面发送到设备预览 | [PreviewNavViewController.swift](SFIntegration/Modules/PreviewVideo/ViewController/PreviewNavViewController.swift) |
| 视频预览 | 视频投屏 | 将视频画面发送到设备预览 | [PreviewVideoV3ViewController.swift](SFIntegration/Modules/PreviewVideo/ViewController/PreviewVideoV3ViewController.swift) |
| 视频预览 | 电子吧唧 | 预览并发送电子徽章素材 | [PreviewBadageReadyViewController.swift](SFIntegration/Modules/PreviewVideo/ViewController/PreviewBadageReadyViewController.swift) |
| GUIBuilder | 表盘编辑 | 使用 GUIBuilderSDK 编辑表盘 | [GUIBuildeViewController.swift](SFIntegration/Modules/GUIBuilder/ViewController/GUIBuildeViewController.swift) |
| Read Log | Reader | 读取设备日志和诊断数据 | [SFReadLogViewController.swift](SFIntegration/Modules/ReaderModule/ViewController/SFReadLogViewController.swift) |
| 图像处理 | EZip Test | 测试 EZip 图像压缩 | [EZipTestViewController.swift](SFIntegration/Modules/EZip/ViewController/EZipTestViewController.swift) |
| 视频处理 | Convert Video To Strip Mp4 | 将视频转换为条带视频或单帧图片 | [ConvertVideoViewController.swift](SFIntegration/Modules/Video/ConvertVideoViewController.swift) |

### 开启 Legacy Module 后额外显示的模块

| 分组 | 功能入口 | 简介 | ViewController 源码 |
| --- | --- | --- | --- |
| OTA DFU | OTA NAND | 升级 NAND Flash 设备固件 | [NandOTAMainVC.swift](SFIntegration/Modules/IntegratedOTAModule/OTANand/NandOTAMainVC/NandOTAMainVC.swift) |
| OTA DFU | OTA NorV2 | 使用 V2 协议升级 NOR Flash 设备 | [NorOTAMainVC.swift](SFIntegration/Modules/IntegratedOTAModule/OTANor/NorOTAMainVC/NorOTAMainVC.swift) |
| OTA DFU | OTA NorV1 | 使用 V1 协议升级 NOR Flash 设备 | [NorOTAMainVC.swift](SFIntegration/Modules/IntegratedOTAModule/OTANor/NorOTAMainVC/NorOTAMainVC.swift) |
| 表盘推送 | 表盘推送 | 将表盘资源推送到设备 | [DialPlateMainVC.swift](SFIntegration/Modules/DialPlateModule/DialPlateMainVC/DialPlateMainVC.swift) |

