//
//  SFSpeechRequestEvent.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, SFSpeechRequestEvent) {
    SFSpeechRequestEventStartSession = 100,
    SFSpeechRequestEventTaskRequest = 200,
    SFSpeechRequestEventUpdateConfig = 201,
    SFSpeechRequestEventFinishSession = 102,
    SFSpeechRequestEventHandshakeRsp = 510,
    SFSpeechRequestEventLinkDisconnectNotify = 502,
    SFSpeechRequestEventHeartBeatRsp = 511,
};

NS_ASSUME_NONNULL_END
