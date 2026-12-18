//
//  SifliOpusDecoder.h
//  SifliOpusLib
//
//  Created by congqiang on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// raw Opus packet -> PCM 解码器。
/// 非线程安全，每个实例持有独立的 libopus 解码器状态。
@interface SifliOpusDecoder : NSObject

/// 输出采样率，如 16000
@property (nonatomic, assign, readonly) int sampleRate;
/// 输出声道数，如 1
@property (nonatomic, assign, readonly) int channels;

/// 创建解码器。
/// @param sampleRate 输出采样率
/// @param channels   输出声道数
/// @return 解码器实例；创建失败返回 nil
- (nullable instancetype)initWithSampleRate:(int)sampleRate
                                   channels:(int)channels NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

/// 解码一个 raw Opus packet。
/// @param rawOpusPacket 纯 Opus packet 数据
/// @return 小端序 16bit PCM 数据；解码失败返回 nil
- (nullable NSData *)decode:(NSData *)rawOpusPacket;

/// 销毁解码器，释放 native 内存。可重复调用。
- (void)close;

@end

NS_ASSUME_NONNULL_END
