//
//  ImageConvertor.h
//  eZIPSDK
//
//  Created by Sifli on 2021/11/12.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
///2.3.12 增加透明色支持
///2.3.13  winsize 2048
static NSString * const keZipSDKVersion = @"2.3.13";


@interface ImageMiConvertor : NSObject


///// png格式文件转为ezipBin类型。转换失败返回nil。
///// @param pngData png文件数据
///// @param eColor 颜色字符串
///// @param eType eizp类型
///// @param binType bin类型
//+(nullable NSData *)EBinFromPNGData:(NSData *)pngData eColor:(NSString *)eColor eType:(uint8_t)eType binType:(uint8_t)binType;


/// png格式文件转为ezipBin类型。转换失败返回nil。V2.1
/// @param pngData png文件数据
/// @param eColor 颜色字符串 color type as below: rgb565, rgb565A, rbg888, rgb888A
/// @param eType eizp类型 0 keep original alpha channel;1 no alpha chanel
/// @param binType bin类型 0 to support rotation; 1 for no rotation
/// @param boardType 主板类型 @See SFBoardType 0:55x 1:56x  2:52x
/// @return ezip or apng result, nil for fail
//+(nullable NSData *)EBinFromPNGData:(NSData *)pngData
//                             eColor:(NSString *)eColor
//                              eType:(uint8_t)eType
//                            binType:(uint8_t)binType
//                          boardType:(SFBoardType)boardType;


/// Nor 方案 将png格式文件序列转为ezipBin类型。转换失败返回nil。V2.2
/// @param pngDatas png文件数据序列
/// @param eColor 颜色字符串 color type as below: rgb565, rgb565A, rbg888, rgb888A
/// @param eType eizp类型 0 keep original alpha channel;1 no alpha chanel
/// @param binType bin类型 0 to support rotation; 1 for no rotation
/// @param boardType 主板类型 @See SFBoardType 0:55x 1:56x  2:52x
/// @return ezip or apng result, nil for fail
//+(nullable NSData *)EBinFromPngSequence:(NSArray<NSData *> *)pngDatas
//                               eColor:(NSString *)eColor
//                                eType:(uint8_t)eType
//                              binType:(uint8_t)binType
//                            boardType:(SFBoardType)boardType;


/// 将pixel格式的png 转为ezip bin数据
/// @param pixelData pixel png数据3553
/// @param width  宽
/// @param height 高
/// @param eColor 颜色字符串 color type as below: rgb565, rgb565A, rbg888, rgb888A
/// @param eType eizp类型 0 keep original alpha channel;1 no alpha chanel
/// @param binType  bin类型 0 to support rotation; 1 for no rotation
/// @param boardType 主板类型 @See SFBoardType 0:55x 1:56x  2:52x
//+(nullable NSData *)pngToEzipPixel:(NSData *)pixelData
//                             width:(NSInteger)width
//                            height:(NSInteger)height
//                            eColor:(NSString *)eColor
//                             eType:(uint8_t)eType
//                           binType:(uint8_t)binType
//                         boardType:(SFBoardType)boardType;

/// 小米固定参数接口，内部调用pngToEzipPixel
/// @param pixelData pixel png data bgra
/// @param width 宽
/// @param height 高
+(nullable NSData *)pngToEzipMi:(NSData *)pixelData width:(NSInteger)width height:(NSInteger)height alpha:(BOOL)alpha;

/// 等同于调用pngToEzipMi:width:height:alpha，alpha = NO
/// @param pixelData pixel png数据 3553
/// @param width 宽
/// @param height 高
+(nullable NSData *)pngToEzipMi:(NSData *)pixelData width:(NSInteger)width height:(NSInteger)height;
@end

NS_ASSUME_NONNULL_END
