# SifliVideoSDK 使用说明

## 1. 概述

SifliVideoSDK 用于在 iOS 上将视频转换为思澈设备可播放的 siflijpg 条带视频，或提取单帧生成 SFJPG1 图片。

- **输入**：FFmpeg 可解码的视频文件，支持 H.264（MP4）或裸 Annex B 码流；可附带第一条音频轨。
- **输出**：siflijpg 条带容器视频（可合并 MP3 音频），或单张 `.sfjpg` 原始帧图片。
- **回调**：进度、完成和日志回调均在主线程执行。
- **输出安全**：输出目录会自动创建，先写入临时文件，转换和校验成功后再原子替换目标文件；失败不会覆盖已有输出。
- **当前版本**：`1.0.1`（定义在 `VersionConstant.h` 的 `kSDKVersion` 中，每次提交的第一条日志会输出版本号）。

SDK 对外只暴露 `SFVideoToStripMp4Manager`、`SFVideoParameter`、`SFVideoToStripMp4ManagerDelegate`、`SFVideoToStripMp4Stage`、`SFVideoToStripMp4ErrorCode` 等接口，内部编码与封装实现不对外公开。

## 2. 集成

支持手动导入 XCFramework 或使用 Swift Package Manager。

### 2.1 导入 XCFramework

1. 将 `SifliVideoSDK.xcframework` 拖入工程的 **Frameworks, Libraries, and Embedded Content**。
2. 勾选 **Embed & Sign**（SDK 以动态库方式打包）。
3. 在需要使用 SDK 的文件中导入：

```swift
import SifliVideoSDK
```

Objective-C：

```objc
@import SifliVideoSDK;
// 或
#import <SifliVideoSDK/SifliVideoSDK.h>
```

系统要求：iOS 15.0 及以上。XCFramework 已包含真机 arm64 与模拟器 arm64/x86_64 架构。

### 2.2 使用 Swift Package Manager

在 Xcode 中选择 **File > Add Package Dependencies...**，输入仓库地址：

```text
https://github.com/OpenSiFli/SifliVideoSDK_ios.git
```

选择 `SifliVideoSDK` 产品添加到目标后，同样通过 `import SifliVideoSDK` 使用。

也可以在 `Package.swift` 的 dependencies 中添加：

```swift
.package(url: "https://github.com/OpenSiFli/SifliVideoSDK_ios.git", from: "1.0.2")
```

并在目标依赖中加入对应的 `SifliVideoSDK` 产品。

## 3. 初始化

参照 `ConvertVideoViewController.swift` 中的接入方式，关键步骤如下。

### 3.1 创建 Manager 并设置代理

```swift
import UIKit
import SifliVideoSDK

final class ConvertVideoViewController: UIViewController {
    // 每个页面持有一个 Manager 实例
    private let manager = SFVideoToStripMp4Manager()

    override func viewDidLoad() {
        super.viewDidLoad()
        manager.delegate = self
    }
}
```

`delegate` 为弱引用，不会延长代理对象的生命周期。代理释放后转换仍会继续完成，只是不再收到回调。

### 3.2 设置参数并提交转换

```swift
let parameter = SFVideoParameter()
parameter.image = false      // 视频模式
parameter.audio = true       // 合并第一条音频轨
parameter.width = 410
parameter.height = 494
parameter.rows = 50
parameter.fps = 28
parameter.frames = 0         // 0 表示不限制帧数
parameter.quality = 3

manager.convertVideoToStripMp4(
    fromPath: inputURL.path,
    toPath: outputURL.path,
    parameter: parameter
)
```

输入输出路径直接使用 App 沙盒中的文件路径即可。输出路径由调用方决定，界面示例中的命名为：

- 视频：`<原文件名>_strip.mp4.bin`
- 单帧图片：`<原文件名>_strip.sfjpg`

### 3.3 实现回调

```swift
extension ConvertVideoViewController: SFVideoToStripMp4ManagerDelegate {
    func onLog(_ msg: String) {
        appendLog(msg)
    }

    func onProgress(_ stage: SFVideoToStripMp4Stage, current: Int64, total: Int64) {
        // 根据阶段和当前/总数更新进度界面
    }

    func onComplete(_ success: Bool, errorCode: SFVideoToStripMp4ErrorCode, message: String?) {
        if success {
            // 输出文件已发布，可进行分享或发送
        } else {
            // 展示 errorCode 和 message
        }
    }
}
```

## 4. 接口方法

### 4.1 SFVideoToStripMp4Manager

```objc
@property (nonatomic, weak, nullable) id<SFVideoToStripMp4ManagerDelegate> delegate;

- (void)convertVideoToStripMp4FromPath:(NSString *)inputPath
                                toPath:(NSString *)outputPath
                             parameter:(SFVideoParameter *)parameter;
```

| 接口 / 属性 | 说明 |
|---|---|
| `delegate` | 弱引用代理。修改只影响之后提交的任务；每个任务在提交时弱引用当时的代理。 |
| `convertVideoToStripMp4FromPath:toPath:parameter:` | 异步提交一次转换，立即返回，结果通过代理回调。`parameter` 会在提交时复制一份快照，之后修改原对象不影响本次任务。 |

使用约束：

- **每个 Manager 同时只执行一个转换任务**。任务进行中再次提交会返回 `SFVideoToStripMp4ErrorCodeBusy`,如果有多个视频要转换建议串行调度。
- 路径不能为空；输入必须是存在的文件；输出路径不能与输入相同，也不能是已存在的目录。
- 输出目录不存在时会自动创建。
- 仅当转换（以及音频合并校验）成功后才发布输出文件。
- 输出格式不依赖文件扩展名，调用方按约定命名即可。

### 4.2 SFVideoParameter

转换参数，默认值与 `jpeg_strip.py` 保持一致。

| 属性 | 类型 | 默认值 | 取值范围 | 说明 |
|---|---|---|---|---|
| `audio` | `BOOL` | `NO` | - | 合并输入文件的第一条音频轨。输入必须包含音频；不能与 `image` 同时开启。 |
| `image` | `BOOL` | `NO` | - | 仅输出一张原始 SFJPG1 帧图片。开启后不能同时开启 `audio`。 |
| `width` | `NSInteger` | `480` | `1...2047` | 输出宽度（像素）。 |
| `height` | `NSInteger` | `480` | `1...2047` | 输出高度（像素）。 |
| `rows` | `NSInteger` | `64` | `1...65535` | 每条 JPEG 条带包含的行数。 |
| `fps` | `NSInteger` | `28` | `1...1000` | 输出帧率。 |
| `frames` | `NSInteger` | `0` | `>= 0` | 输出帧数上限，`0` 表示不限制；仅视频模式生效。 |
| `quality` | `NSInteger` | `3` | `2...31` | FFmpeg MJPEG 的 qscale，数值越小质量越高。 |

参数不合法时，`onComplete` 返回 `SFVideoToStripMp4ErrorCodeInvalidArgument`。

### 4.3 SFVideoToStripMp4ManagerDelegate

所有回调都在主线程执行，且每次提交都会调用一次 `onComplete:`。

```objc
@protocol SFVideoToStripMp4ManagerDelegate <NSObject>

- (void)onProgress:(SFVideoToStripMp4Stage)stage current:(int64_t)current total:(int64_t)total;

- (void)onComplete:(BOOL)success
         errorCode:(SFVideoToStripMp4ErrorCode)errorCode
           message:(nullable NSString *)message;

- (void)onLog:(NSString *)msg;
@end
```

| 回调 | 说明 |
|---|---|
| `onProgress:current:total:` | 进度回调，约每 100 ms 最多触发一次，阶段结束时一定会回调最终值。`total <= 0`（通常为 `-1`）表示总数未知或为估算值。 |
| `onComplete:errorCode:message:` | 每次提交调用一次。包括参数错误、`Busy` 等提前失败的情况。`success == YES` 表示输出文件已发布，此时 `errorCode` 为 `Success`；失败时 `message` 描述原因。 |
| `onLog:msg:` | 带类名前缀的日志，例如 `[SFVideoToStripMp4Manager] ...`。每次提交的第一条日志包含 SDK 版本号；日志先于 `onComplete:` 回调。 |

#### 进度阶段 SFVideoToStripMp4Stage

| 枚举值 | 原始值 | 说明 |
|---|---|---|
| `SFVideoToStripMp4StageVideo` | `1` | 视频帧编码；开启音频时也用于视频帧合并阶段。单帧图片模式同样使用该阶段（`0/1` 到 `1/1`）。 |
| `SFVideoToStripMp4StageAudioAndMux` | `2` | 编码 MP3 并将音频与视频交错写入输出容器。仅在 `audio = YES` 时出现。 |
| `SFVideoToStripMp4StageVerifyAudio` | `3` | 校验合并后的 MP3 音频帧及视频数据。仅在 `audio = YES` 时出现。 |

对于视频阶段，运行中 `total` 可能是预估帧数或 `-1`（未知），阶段结束时 `total` 为实际帧数。

#### 日志示例

```text
[SFVideoToStripMp4Manager] convertVideoToStripMp4FromPath: SifliVideoSDK version=1.0.1
[SFVideoToStripMp4Manager] convertVideoToStripMp4FromPath: 11.mp4 -> 11_strip.mp4.bin, options=<SFVideoParameter: 0x... image=0 audio=1 410x494 rows=50 fps=28 frames=0 quality=3>
[SFVideoToStripMp4Manager] encodeVideoFromPath: estimated frames=281
[SFVideoToStripMp4Manager] encodeVideoFromPath: encoded frames=281, maxPacket=17860
[SFVideoToStripMp4Manager] muxAudioFromPath: MP3 44100 Hz, channels=1, bitrate=96000
[SFVideoToStripMp4Manager] verifyMuxFromPath: checking mux, video=281, audio=386
[SFVideoToStripMp4Manager] verifyMuxFromPath: video packets and MP3 audio verified
[SFVideoToStripMp4Manager] runConversionFromPath: published 11_strip.mp4.bin
```

## 5. 错误码介绍

错误码定义在 `SFVideoToStripMp4ErrorCode.h` 中，通过 `onComplete:errorCode:message:` 返回。

| 枚举值 | 原始值 | 说明 | 常见原因 |
|---|---|---|---|
| `SFVideoToStripMp4ErrorCodeSuccess` | `0` | 转换成功，输出文件已发布。 | `success == YES`，`message` 为 `OK`。 |
| `SFVideoToStripMp4ErrorCodeInvalidArgument` | `1` | 参数或输入输出路径不合法。 | `parameter` 为 `nil`；宽高、行数、帧率、质量或帧数超出范围；`image` 与 `audio` 同时开启；路径为空；输入不存在；输出与输入相同或是目录；原生解码器拒绝参数。 |
| `SFVideoToStripMp4ErrorCodeBusy` | `2` | 当前 Manager 已有转换任务在执行。 | 同一个 Manager 在前一次任务完成前重复提交。等待完成或使用新的 Manager 实例。 |
| `SFVideoToStripMp4ErrorCodeIO` | `3` | 输出文件无法写入或校验失败。 | 输出目录无法创建；临时文件创建失败；磁盘写入或重命名发布失败。 |
| `SFVideoToStripMp4ErrorCodeConversion` | `4` | 媒体解码、编码、转换或音频处理失败。 | 输入无法解码或不含视频帧；开启音频但输入没有音轨；FFmpeg 编码或封装校验失败。 |
