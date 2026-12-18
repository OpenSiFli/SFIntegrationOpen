//
//  SFSpeechErrorCode.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, SFSpeechErrorCode) {
    SFSpeechErrorCodeDebugError = 100,
    SFSpeechErrorCodeFailToParsePacket = 110,
    SFSpeechErrorCodeRemoteNotReady = 120,
};

NS_ASSUME_NONNULL_END
