//
//  SFSpeechRequest.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SFSpeechRequest : NSObject
@property (nonatomic, assign, readonly) NSInteger eventCode;
- (instancetype)initWithEventCode:(NSInteger)eventCode;
- (instancetype)init NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
