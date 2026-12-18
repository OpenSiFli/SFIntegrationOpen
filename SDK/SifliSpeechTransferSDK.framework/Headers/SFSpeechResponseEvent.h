//
//  SFSpeechResponseEvent.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, SFSpeechResponseEvent) {
    SFSpeechResponseEventSessionStarted = 150,
    SFSpeechResponseEventSessionFinished = 152,
    SFSpeechResponseEventSessionFailed = 153,
    SFSpeechResponseEventUsageResponse = 154,
    SFSpeechResponseEventAudioMuted = 250,
    SFSpeechResponseEventTtsSentenceStart = 350,
    SFSpeechResponseEventTtsSentenceEnd = 351,
    SFSpeechResponseEventTtsResponse = 352,
    SFSpeechResponseEventSourceSubtitleStart = 650,
    SFSpeechResponseEventSourceSubtitleResponse = 651,
    SFSpeechResponseEventSourceSubtitleEnd = 652,
    SFSpeechResponseEventTranslationSubtitleStart = 653,
    SFSpeechResponseEventTranslationSubtitleResponse = 654,
    SFSpeechResponseEventTranslationSubtitleEnd = 655,
    SFSpeechResponseEventHandshakeRequest = 500,
    SFSpeechResponseEventHeartBeatReq = 501,
};

NS_ASSUME_NONNULL_END
