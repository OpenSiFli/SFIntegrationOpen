//
//  AudioTaskRequest.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <SifliSpeechTransferSDK/SFSpeechRequest.h>

NS_ASSUME_NONNULL_BEGIN

@interface AudioTaskRequest : SFSpeechRequest
@property (nonatomic, assign, readonly) NSInteger sequence;
@property (nonatomic, strong, readonly, nullable) NSData *audioData;
- (instancetype)initWithEventCode:(NSInteger)eventCode sequence:(NSInteger)sequence audioData:(nullable NSData *)audioData NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
