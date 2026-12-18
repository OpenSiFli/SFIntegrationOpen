//
//  SifliOggDecoder.h
//  SifliOpusLib
//
//  Created by congqiang on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Ogg Opus 解封装器。
///
/// 提供两种用法：
/// 1. 类方法 decodeOggOpus2RawOpus: 一次性传入完整 Ogg 流，返回全部 packet，适合离线/整句处理。
/// 2. 实例方法 feed: / finish: 流式解析，适合边收边处理。
///    每个实例内部持有独立的 libogg 状态，非线程安全。
@interface SifliOggDecoder : NSObject

/// 一次性将完整 Ogg Opus 字节流解封装为 raw Opus packet 数组。
/// 内部使用独立的无状态解析，不影响任何实例状态。
///
/// @param oggOpusData 完整 Ogg 容器字节流
/// @return 每个元素是一个完整的 raw Opus packet（NSData）；失败返回 nil
+ (nullable NSArray<NSData *> *)decodeOggOpus2RawOpus:(NSData *)oggOpusData;

/// 追加一段 Ogg 字节，返回本次新产生的完整 raw Opus packet。
/// 已经返回过的 packet 不会重复返回。
///
/// @param oggData 新收到的 Ogg 字节分片
/// @return 本次新完整的 packet 数组；没有新 packet 时返回 nil 或空数组
- (nullable NSArray<NSData *> *)feed:(NSData *)oggData;

/// 结束当前 Ogg 流，返回可能残留的完整 packet，并重置内部状态。
/// 通常在 TTS_SENTENCE_END 时调用。
///
/// @return 残留的 packet 数组；通常为空或 nil
- (nullable NSArray<NSData *> *)finish;

/// 重置解析状态，准备接收新一句 Ogg 流。
/// 可在 TTS_SENTENCE_START 时调用，也可直接 new 一个新实例。
- (void)reset;

@end

NS_ASSUME_NONNULL_END
