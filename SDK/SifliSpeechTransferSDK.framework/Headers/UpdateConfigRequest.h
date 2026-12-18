//
//  UpdateConfigRequest.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <SifliSpeechTransferSDK/SFSpeechRequest.h>
#import <SifliSpeechTransferSDK/SFSpeechConfig.h>

NS_ASSUME_NONNULL_BEGIN

@interface UpdateConfigRequest : SFSpeechRequest
@property (nonatomic, strong, readonly) SFSpeechConfig *config;
- (instancetype)initWithEventCode:(NSInteger)eventCode config:(SFSpeechConfig *)config NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
