//
//  SifliSpeechTransferSDK.h
//  SifliSpeechTransferSDK
//
//  Created by congqiang on 2026/11/16.
//

#import <Foundation/Foundation.h>

//! Project version number for SifliSpeechTransferSDK.
FOUNDATION_EXPORT double SifliSpeechTransferSDKVersionNumber;

//! Project version string for SifliSpeechTransferSDK.
FOUNDATION_EXPORT const unsigned char SifliSpeechTransferSDKVersionString[];

// In this header, you should import all the public headers of your framework using statements like #import <SifliSpeechTransferSDK/PublicHeader.h>

// MARK: - Public
#import <SifliSpeechTransferSDK/VersionConstant.h>
#import <SifliSpeechTransferSDK/SFSpeechErrorCode.h>
#import <SifliSpeechTransferSDK/SFSpeechRequestEvent.h>
#import <SifliSpeechTransferSDK/SFSpeechResponseEvent.h>

// Manager (public entry)
#import <SifliSpeechTransferSDK/ISFSpeechTransferManagerCallback.h>
#import <SifliSpeechTransferSDK/SFSpeechTransferManager.h>

// Packet types referenced by the public manager callback
#import <SifliSpeechTransferSDK/SFSpeechRequest.h>
#import <SifliSpeechTransferSDK/SFSpeechResponse.h>
#import <SifliSpeechTransferSDK/StartSessionRequest.h>
#import <SifliSpeechTransferSDK/UpdateConfigRequest.h>
#import <SifliSpeechTransferSDK/AudioTaskRequest.h>
#import <SifliSpeechTransferSDK/FinishSessionRequest.h>
