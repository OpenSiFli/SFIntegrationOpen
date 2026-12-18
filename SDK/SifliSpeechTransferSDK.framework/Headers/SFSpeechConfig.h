//
//  SFSpeechConfig.h
//  SifliSpeechTransferSDK
//
//  Created by OpenCode on 2026/11/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface SFSpeechConfig : NSObject
@property (nonatomic, copy, readonly) NSString *sourceLang;
@property (nonatomic, copy, readonly) NSString *targetLang;
@property (nonatomic, assign, readonly) uint8_t upLinkFormat;
@property (nonatomic, assign, readonly) uint8_t downLinkFormat;
@property (nonatomic, assign, readonly) uint8_t mode;

- (instancetype)initWithSourceLang:(NSString *)sourceLang
                        targetLang:(NSString *)targetLang
                      upLinkFormat:(uint8_t)upLinkFormat
                    downLinkFormat:(uint8_t)downLinkFormat
                             mode:(uint8_t)mode NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

- (BOOL)needDownTTSAudio;
- (BOOL)needDownSourceText;
- (BOOL)needDownTargetText;
- (NSString *)descriptionText;
@end

NS_ASSUME_NONNULL_END
