//
//  FinishSessionRequest.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <SifliSpeechTransferSDK/SFSpeechRequest.h>

NS_ASSUME_NONNULL_BEGIN

@interface FinishSessionRequest : SFSpeechRequest
@property (nonatomic, assign, readonly) NSInteger reason;
- (instancetype)initWithEventCode:(NSInteger)eventCode reason:(NSInteger)reason NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
