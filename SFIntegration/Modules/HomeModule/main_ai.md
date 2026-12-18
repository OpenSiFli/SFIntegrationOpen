# 首页排版优化
## 概述
目前的首页是用代码硬编码的FirstVC,参照

```
/Users/Zhuanz/hecq/mac2018/Sifli/SFIntegrationWorkspace/SFIntegration/SFIntegration/Modules/HomeModule/FirstVC/FirstVC.swift 
```
现在希望将它优化为UITableView + 数据驱动的分组导航列表

## 任务1
将现有功能迁移为UITableView + 数据驱动的分组导航列表。
我已经在 Model目录定义了一些基础文件
```
/Users/Zhuanz/hecq/mac2018/Sifli/SFIntegrationWorkspace/SFIntegration/SFIntegration/Modules/HomeModule/Model/SFMainNavItem.swift
```
```
/Users/Zhuanz/hecq/mac2018/Sifli/SFIntegrationWorkspace/SFIntegration/SFIntegration/Modules/HomeModule/Model/SFMainNavGroup.swift
```
```
/Users/Zhuanz/hecq/mac2018/Sifli/SFIntegrationWorkspace/SFIntegration/SFIntegration/Modules/HomeModule/Model/SFMainNavId.swift
```

FirstVC.swift 中，顶部保留 versionLabel,logButton
另外还要增加一个设备面板，可以选择设备，显示设备的蓝牙UUID,
传输模式lable,和一个传输模式按钮，点击传输模式按钮可以在枚举中选择
typedef NS_ENUM(NSUInteger, SFTransmissionMode) {
    //蓝牙 ble方式
    SFTransmissionModeBle = 0,
    //socket方式，用于pan,手机开启wifi热点的情形。
    SFTransmissionModeSocketServer = 2,
    SFTransmissionModeSocketClient = 3
};
因此FirstVC上应该有两个成员targetIdentifer,transMode.

它下面的其他跳转功能按钮用UITableView 来代替。
每一个跳转按钮 对应一个 SFMainNavItem，item的navId 统一生成枚举到 SFMainNavId.swift

 分组
- OTA DFU
  OTA V3
  OTA Nor Offline
  OTA NAND
  OTA NorV2
  OTA NorV1
  
- 表盘推送
    表盘推送
    表盘推送V2
- 运动健康
    运动健康
- 视频预览
    地图投屏
    视频投屏
    电子吧唧
- GUIBuilder
    表盘编辑(现在FirstVC中叫 GUIBuilder SDK)
- Read Log
    Reader
- 图像处理
    EZip Test
    
下面的功能项可以去掉
Test Automation,BT Connect Back,PeerCheck,
去掉的功能在页面注释中说明名字和原来跳转的页面即可。


视图
使用SFMainNavItemTableViewCell 来显示 SFMainNavItem
```
/Users/Zhuanz/hecq/mac2018/Sifli/SFIntegrationWorkspace/SFIntegration/SFIntegration/Modules/HomeModule/View/SFMainNavItemTableViewCell.swift

/Users/Zhuanz/hecq/mac2018/Sifli/SFIntegrationWorkspace/SFIntegration/SFIntegration/Modules/HomeModule/View/SFMainNavItemTableViewCell.xib
```

将修改限制在上面提到的文件你应该就可以完成这个UI迁移升级。跳转代码你可以保持原来的形式，你修改后，我再做进一步的简化。

## 任务2
1. 顶部的deviceStack 中再增加一项lable: Legacy Module,它的操作是一个UISwitch 选项。默认不打开，打开表示是否显示 遗留模块。
  因此需要有一个私有成员showLegacyModule
2. Legacy Module 遗留模块包含
  OTA Nor Offline
  OTA NAND
  OTA NorV2
  OTA NorV1
  
- 表盘推送
    表盘推送
    表盘推送V2
- 运动健康
    运动健康
    
3. 导航列表groups 的使用方式
 ViewDidLoad时构建一个空的集合。
 现在的创建方式
 
     private let groups = [
        SFMainNavGroup(name: "OTA DFU", items: [
            SFMainNavItem(navId: .otaV3, name: "OTA V3"),
            SFMainNavItem(navId: .otaNorOffline, name: "OTA Nor Offline"),
            SFMainNavItem(navId: .otaNand, name: "OTA NAND"),
            SFMainNavItem(navId: .otaNorV2, name: "OTA NorV2"),
            SFMainNavItem(navId: .otaNorV1, name: "OTA NorV1")
        ]),
        SFMainNavGroup(name: "表盘推送", items: [
            SFMainNavItem(navId: .dialPlate, name: "表盘推送"),
            SFMainNavItem(navId: .dialPlateV2, name: "表盘推送V2")
        ]),
        SFMainNavGroup(name: "运动健康", items: [
            SFMainNavItem(navId: .health, name: "运动健康")
        ]),
        SFMainNavGroup(name: "视频预览", items: [
            SFMainNavItem(navId: .previewNav, name: "地图投屏"),
            SFMainNavItem(navId: .previewVideo, name: "视频投屏"),
            SFMainNavItem(navId: .previewBadge, name: "电子吧唧")
        ]),
        SFMainNavGroup(name: "GUIBuilder", items: [
            SFMainNavItem(navId: .guiBuilder, name: "表盘编辑")
        ]),
        SFMainNavGroup(name: "Read Log", items: [
            SFMainNavItem(navId: .reader, name: "Reader")
        ]),
        SFMainNavGroup(name: "图像处理", items: [
            SFMainNavItem(navId: .ezip, name: "EZip Test")
        ])
    ]
    改为一个方法populateNavItems 传入2个参数groups,showLegacyModule.
    根据是否显示Legacy Module来填充groups。
    在Legacy Module 开关切换的时候清空 groups，并调用populateNavItems填充，之后
            tableView.reloadData.
            
  4.  populateNavItems 的时候给每一个SFMainNavItem 生成desc描述信息，你可以根据功能生成一个简短描述。
  对应的在SFMainNavItemTableViewCell 上显示这个描述信息。         
