//
//  ISFSpeechTransferManagerCallback.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <Foundation/Foundation.h>
#import <SifliOCore/SFCoreError.h>

NS_ASSUME_NONNULL_BEGIN

@class SFSpeechRequest;
@class StartSessionRequest;
@class UpdateConfigRequest;
@class AudioTaskRequest;
@class FinishSessionRequest;

@protocol ISFSpeechTransferManagerCallback <NSObject>

/// 0 空闲；1 连接中；2 工作中
- (void)onManagerStatusChanged:(NSInteger)status;

/// 任务完成，响应结果
- (void)onComplete:(BOOL)success error:(nullable SFCoreError *)error;

- (void)onStartSessionRequest:(StartSessionRequest *)request;
- (void)onUpdateConfigRequest:(UpdateConfigRequest *)request;
- (void)onAudioTaskRequest:(AudioTaskRequest *)request;
- (void)onFinishSessionRequest:(FinishSessionRequest *)request;
- (void)onProgressWithUpBytes:(long)upBytes downBytes:(long)downBytes;

@end

NS_ASSUME_NONNULL_END
