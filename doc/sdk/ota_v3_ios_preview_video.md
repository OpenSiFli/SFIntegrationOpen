# OTA V3 PreviewVideo SDK
## 1.集成
- 导入SifliOCore.xcframework，SifliSol2Model.xcframework，SifliPreviewSDK.xcframework。SifliImageLib.xcframework

```
import SifliPreviewSDK
import SifliSol2Model
import SifliOCore
import SifliImageLib
```


-  初始化

```objective-c
@property (nonatomic,strong) SFPreviewImageManager *imageManager;

- (void)initSifliSdk{
    self.imageManager = [SFPreviewImageManager shared];
    self.transMode = [SFNaviOption shared].transMode;
    SifliImageHelperIml *imageHelper = [[SifliImageHelperIml alloc]init];
    [self.imageManager initSdkWithTransmissionMode:self.transMode imageHelper:imageHelper];
    self.imageManager.delegate = self;
}
```
- SifliImageHelperIml 是SifliImageLib提供的图形编码库接口

## 2.接口调用
### 2.1 SFPreviewImageManager 接口介绍

startPreviewVideo 发起预览

```objective-c

/// 发起视频预览,用于transMode = SFTransmissionModeBle
/// 发起蓝牙连接，之后初始化传输，在状态未就绪前发送到priviewVideoSample的采样数据会被丢弃
/// - Parameter configration: 配置参数
- (void)startPreviewVideo:(SFPreviewImageConfigration *)configration targetIdentifier:(NSString *)identifier;

/// 发起视频预览 仅用于transMode = SFTransmissionModeSocketServer
/// - Parameter configration: config
- (void)startPreviewVideoAsSocketServer:(SFPreviewImageConfigration *)configration;

/// 发起视频预览，仅用于transMode = SFTransmissionModeSocketClient
/// - Parameters:
///   - configration: config
///   - ip: ip 地址
///   - port: 端口
- (void)startPreviewVideoAsSocketClient:(SFPreviewImageConfigration *)configration ip:(NSString *)ip port:(uint16_t)port;

```

previewVideoSample 发送图像采样

```objective-c
/// 向手表端发送视频采样
/// sdk根据SFPreviewVideoConfigration 的配置对采样进行处理，之后将jpeg数据通过蓝牙发送到手表端
/// - Parameter sample: 视频数据采样，通过AVCaptureVideoDataOutput 获得;
/// - Parameter timeStamp:Unix时间戳的低4字节
- (void)previewVideoSample:(UIImage *)sample timeStamp:(NSTimeInterval)timeStamp;

/// 发送 CVPixelBuffer 图像数据到投屏模块 (高性能接口)
/// - Parameters:
///   - sample: CVPixelBufferRef 图像数据
///   - timeStamp: timeStamp 时间戳
- (void)previewPixelSample:(CVPixelBufferRef)sample timeStamp:(NSTimeInterval)timeStamp;

/// 向固件发送音频数据
/// - Parameter audioData: 音频数据
/// - Parameter timeStamp: 时间戳
- (void)previewAudio:(NSData *)audioData timeStamp:(NSTimeInterval)timeStamp;

/// 向手表端发送视频采样
/// sdk根据SFPreviewVideoConfigration 的配置对采样进行处理，之后将jpeg数据通过蓝牙发送到手表端
/// - Parameter sample: 视频数据采样，通过AVCaptureVideoDataOutput 获得;
- (void)previewVideoSample:(CMSampleBufferRef)sample;

/// 预览导航信息
/// - Parameters:
///   - navInfo: 导航信息，速度，距离等组成的json/protobuf
///   - timeStamp: 时间戳
- (void)previewNavInfo:(NSData *)navInfo timeStamp:(NSTimeInterval)timeStamp;

```
stop 停止预览，断开连接

```objective-c
- (void)stop;
```

canSendImage 当前是否可以发送图像采样。

```objective-c
- (BOOL)canSendImage;
```

### 2.1 SFPreviewImageManager 回调委托

```objective-c
/// 蓝牙状态变化回调
- (void)previewImageManager:(SFPreviewImageManager *)manager updateBleState:(SFBleCoreManagerState)state;
///图像预览回调。如果有错则error有值
- (void)previewImageManager:(SFPreviewImageManager *)manager success:(BOOL)success errror:(nullable SFOtaV3Error *)error;
   // 空闲
   // SFBleShellStatusNone = 0,
    //搜索设备
    //SFBleShellStatusSearching = 1,
    //连接设备
   // SFBleShellStatusConnecting = 2,
    //模块工作中
    //SFBleShellStatusModuleWorking = 3
- (void)previewImageManager:(SFPreviewImageManager *)manager updateManagerState:(SFBleShellStatus)state;
///当前帧的发送进度，当进度达到一定时开始制作新帧
- (void)previewImageManager:(SFPreviewImageManager *)manager makeNextFrame:(float) process;
///初始化命令就绪，可以开始发送图片
- (void)previewImageManageReadyToSendImage;

@optional
/// 实时帧率
/// @param manager self
/// @param fps 帧率
- (void)previewImageManager:(SFPreviewImageManager *)manager fps:(float)fps;

/// 即将发送的图片数据
/// @param manager self
/// @param jpgData jpg数据
- (void)previewImageManager:(SFPreviewImageManager *)manager onImageMake:(NSData *)jpgData;

```
### 2.3 发起预览
请参照demo中 MultiMapViewController.m

```objective-c
    NSInteger width = 800;
    NSInteger height = 480;
    CGSize screenSize = CGSizeMake(width, height);//目标设备分辨率
    SFPreviewImageConfigration *config = [[SFPreviewImageConfigration alloc]init];
    config.watchScreenSize = screenSize;
    config.JpegQuality = 0.2;//图像质量
    config.rotation = 0;//旋转角度
  
    self.isWorking = YES;
    [self.imageManager startPreviewVideo:config targetIdentifier:_targetIdentifier];
```

### 2.4 推送图像数据

推送图像数据有2个时机

-  当和设备通信握手就绪进入图像 

```objective-c
///初始化命令就绪，可以开始发送图片
- (void)previewImageManageRreadyToSendImage{
    SFLogInfo(kTAG, @"previewImageManageRreadyToSendImage");
    [self sendSingleimage];
}
```
-  当某张图发送到一定阶段，会要求准备下一张图，此时通过下面的回调通知

```objective-c
- (void)previewImageManager:(SFPreviewImageManager *)manager makeNextFrame:(float) process cacheSize:(NSInteger)cacheSize{
    SFLogInfo(kTAG, @"makeNextFrame %.1f",process);
    [self sendSingleimage];
}
```
手机镜像投屏时，由于有连续数据帧通过previewVideoSample:timeStamp:推送数据，可以判断cacheSize小于等于0时进行推送心跳帧，说明此时屏幕无数据变化，空闲
## 3 音频播报
因为百度导航sdk的内置播报无法自定义，选择外置播报。
参见AppDelegate.m中的配置

```objective-c
[BNaviService_Sound setSoundDelegate:self];
```
外置TTS的处理在目录 src/TKTTSManager中，它基于苹果自身TTS 引擎 AVSpeechSynthesizer。

TKTTSManager 上的属性 playVoiceOnPhone 控制是车机播报还是手机播报


### 3.1 发送音频数据
参见demo中的 MultiMapViewController.m

```objective-c
- (void)sendSingleimage{
    SFLogInfo(kTAG, @"sendSingleimage");
    if(!self.isWorking)return;
    if(self.multiMapView == nil)return;
    
    if(![self.imageManager canSendImage]){
        SFLogInfo(kTAG, @"sendSingleimage canSendImage = NO,ignore");
        return;
    }
    //发送图像
    NSData *voiceData = [[TKTTSManager sharedInstance] fetchVoice];
    if(voiceData != nil){
        SFLogInfo(kTAG, @"sendSingleimage preview audio data %ld",voiceData.length);
        [self.imageManager previewAudio:voiceData];
    }else{
```
发送音频数据之后，系统会在这个音频长度的时间范围内不再产生音频。因为设备需要这些时间进行播报。

## 4.锁屏模式
iOS 系统无法再后台获取地图快照，因此iOS 在锁屏状态下，需要发送导航信息。需要配合车机的设计来自定义。