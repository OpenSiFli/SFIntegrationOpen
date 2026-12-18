//
//  SifliOpusEncoder.h
//  SifliOpusLib
//
//  Created by congqiang on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// PCM -> raw Opus packet 编码器。
/// 非线程安全，每个音频流应使用独立实例。
/// 典型用法：init -> encode -> close，同一路音频复用同一个 encoder 实例。
@interface SifliOpusEncoder : NSObject

/// 输入 PCM 采样率，如 16000
@property (nonatomic, assign, readonly) int sampleRate;
/// 输入 PCM 声道数，如 1
@property (nonatomic, assign, readonly) int channels;

/// 创建编码器。
/// @param sampleRate 输入 PCM 的采样率
/// @param channels   输入 PCM 的声道数
/// @return 编码器实例；创建失败返回 nil
- (nullable instancetype)initWithSampleRate:(int)sampleRate
                                   channels:(int)channels NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

/// 将 16bit 小端序 PCM 数据编码为 raw Opus packet。
/// @param pcmData 小端序 16bit PCM 数据
/// @return 编码后的 raw Opus packet；编码失败或输入非法时返回 nil
- (nullable NSData *)encode:(NSData *)pcmData;

/// 销毁编码器，释放 native 内存。可重复调用。
- (void)close;

@end

NS_ASSUME_NONNULL_END
