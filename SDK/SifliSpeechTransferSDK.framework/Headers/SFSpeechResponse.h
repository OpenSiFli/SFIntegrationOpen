//
//  SFSpeechResponse.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SFSpeechResponse : NSObject
@property (nonatomic, assign, readonly) NSInteger eventCode;
@property (nonatomic, assign) NSInteger sequence;
@property (nonatomic, assign) NSInteger status_code;
@property (nonatomic, assign) BOOL spkChg;
@property (nonatomic, copy, nullable) NSString *message;
@property (nonatomic, copy, nullable) NSString *text;
@property (nonatomic, strong, nullable) NSData *audioData;

- (instancetype)initWithEventCode:(NSInteger)eventCode NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithEventCode:(NSInteger)eventCode text:(nullable NSString *)text;
- (instancetype)initWithEventCode:(NSInteger)eventCode audioData:(nullable NSData *)audioData;
- (instancetype)init NS_UNAVAILABLE;

- (NSData *)marshal;
@end

NS_ASSUME_NONNULL_END
