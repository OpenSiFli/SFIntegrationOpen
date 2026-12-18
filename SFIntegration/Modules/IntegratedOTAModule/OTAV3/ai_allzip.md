# OTA V3 支持All zip 文件
## 概述
阅读代码 OTAV3MainVC
```
/Users/Zhuanz/hecq/mac2018/Sifli/SFIntegrationWorkspace/SFIntegration/SFIntegration/Modules/IntegratedOTAModule/OTAV3/OTAV3MainVC.swift
```

它是一个调用SifliOtaSdk，通过蓝牙进行固件OTA传输升级的模块。它现在的工作方式是通过 选择CtrlFile,
选择ImageFile 逐个添加，然后选择文件类型的方式进行的。

现在固件OTA 文件有了一种新形式，它将ctrl_packet.bin,和其他image file放到一个目录，然后压缩为一个.zip文件。因此，我在页面上添加了 `选择AllZip` 按钮，它的响应方法是clickSelectAllZipButton。希望点击这个按钮后，和clickAddImageFileButton 一样选择一个zip文件回来，然后在一个临时目录解压它，之后查找目录中的file_map.json文件，通过它获得ImageId,ImageFile的对应关系。之后就可以完成自动填写。

            ctrlFileUrl 是固定的对应 ctrl_packet.bin
            
        这里有一个例子的目录，你可以阅读它获得规律
```
/Users/Zhuanz/hecq/mac2018/Sifli/问题排查/OTA/2.0/nand/v2.6.0.1_all_nand
```

## 任务1
编写一个类，让它负责解压allzip文件，并且返回ctrl file rul, 获取image file list.
我建立了一个空白文件和基本返回接口示意 SFAllZipHelper
解压库可以先用ZIP,我已经添加了 import Zip.
你可以在这个类里定义一个临时解压目录，解压之前要清理这个目录或者重建它。
```
/Users/Zhuanz/hecq/mac2018/Sifli/SFIntegrationWorkspace/SFIntegration/SFIntegration/Modules/IntegratedOTAModule/OTAV3/AllZip/SFAllZipHelper.swift
```

## 任务2
调整 OTAV3MainVC.swift,实现 clickSelectAllZipButton 响应逻辑。
通过 SFAllZipHelper 来解析选择的allzip文件。 通过 getCtrlFile 获取ctrl file.当有ctrl file时才继续，将 getImageList 获取到的image file列表添加到 imageFileInfoArray。完成后让fileTableView.reloadData.

