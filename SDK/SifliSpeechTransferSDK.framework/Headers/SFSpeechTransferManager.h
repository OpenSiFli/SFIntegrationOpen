//
//  SFSpeechTransferManager.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <Foundation/Foundation.h>
#import <SifliOCore/SifliOCore.h>
#import <SifliSpeechTransferSDK/ISFSpeechTransferManagerCallback.h>


@class SFSpeechResponse;

NS_ASSUME_NONNULL_BEGIN

@interface SFSpeechTransferManager : NSObject
@property (nonatomic, weak, nullable) id<ISFSpeechTransferManagerCallback> delegate;

+ (SFSpeechTransferManager *)shared;

- (void)initSdkWithTransmissionMode:(SFTransmissionMode)transMode;
- (BOOL)isBusy;
- (void)startWithIdentifer:(NSString *)identifier;
- (void)startWithIP:(NSString *)ip port:(uint16_t)port;
- (void)startAsSocketServer;
- (void)sendSessionStarted;
- (void)startTcpListen:(uint16_t)port;
- (void)stop;
- (void)sendResponse:(SFSpeechResponse *)rsp;
- (void)sendResponseList:(NSArray<SFSpeechResponse *> *)responses;
@end

NS_ASSUME_NONNULL_END
