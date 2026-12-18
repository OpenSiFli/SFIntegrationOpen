//
//  ImagePixelMaker.swift
//  SFIntegration
//
//  Created by congqiang on 2026/5/18.
//

import UIKit

class ImagePixelMaker: NSObject {
    
    
    func pngDataToRGB565Pixels(pngData:Data) -> Data?{
        if let image:UIImage = UIImage.init(data: pngData){
            return self.uiImageToRGB565Pixels(inputImage: image);
        }else{
            return nil;
        }
        
    }
    
    

    func uiImageToRGB565Pixels(inputImage: UIImage) -> Data? {
        // 1. 获取 CGImage 并验证
        guard let cgImage = inputImage.cgImage else {
            return nil
        }
        
        // 2. 获取图像尺寸
        let width = cgImage.width
        let height = cgImage.height
        
        // 3. 定义 RGB565 像素格式参数
        let bytesPerPixel = 2
        let bytesPerRow = bytesPerPixel * width
        let totalBytes = width * height * bytesPerPixel
        
        // 4. 分配内存空间
        let rgb565Data = malloc(totalBytes)
        guard let rgb565Data = rgb565Data else {
            return nil
        }
        
        // 5. 获取 RGBA 数据
        let rgbaBytesPerRow = 4 * width
        let rgbaTotalBytes = width * height * 4
        let rgbaData = malloc(rgbaTotalBytes)
        guard let rgbaData = rgbaData else {
            free(rgb565Data)
            return nil
        }
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: rgbaData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: rgbaBytesPerRow,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            free(rgbaData)
            free(rgb565Data)
            return nil
        }
        
        // 绘制图像到上下文
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        
        // 转换 RGBA 到 RGB565
        let rgbaPixels = rgbaData.assumingMemoryBound(to: UInt8.self)
        let rgb565Pixels = rgb565Data.assumingMemoryBound(to: UInt16.self)
        
        for i in 0..<(width * height) {
            let r = rgbaPixels[i * 4]
            let g = rgbaPixels[i * 4 + 1]
            let b = rgbaPixels[i * 4 + 2]
            
            // RGB565 转换（使用更精确的算法）
            let r5 = (UInt16(r) * 31 + 127) / 255
            let g6 = (UInt16(g) * 63 + 127) / 255
            let b5 = (UInt16(b) * 31 + 127) / 255
            
            rgb565Pixels[i] = (r5 << 11) | (g6 << 5) | b5
        }
        
        // 释放 RGBA 数据
        free(rgbaData)
        
        // 创建 NSData 对象
        let data = Data(bytesNoCopy: rgb565Data, count: totalBytes, deallocator: .free)
        
        return data
    }
    
//    func makeTestRGB3553Data(width: Int, height: Int) -> Data {
//        let gridSpacing = width / 10;
//        let bytesPerPixel = 2
//        let bytesPerRow = bytesPerPixel * width
//        let totalBytes = bytesPerRow * height
//        
//        var data = Data(count: totalBytes)
//        
//        data.withUnsafeMutableBytes { rawBuffer in
//            guard let bytes = rawBuffer.baseAddress?.assumingMemoryBound(to: UInt8.self) else { return }
//            
//            // 颜色定义 (RGB565 小端格式)
//            // 黑色: 0x0000
//            let blackByte0: UInt8 = 0x00
//            let blackByte1: UInt8 = 0x00
//            
//            // 红色: 0xF800 (R=31, G=0, B=0)
//            let redByte0: UInt8 = 0x00   // 低字节
//            let redByte1: UInt8 = 0xF8   // 高字节
//            
//            // 绿色: 0x07E0 (R=0, G=63, B=0)
//            let greenByte0: UInt8 = 0xE0  // 低字节
//            let greenByte1: UInt8 = 0x07  // 高字节
//            
//            for y in 0..<height {
//                for x in 0..<width {
//                    let byteOffset = (y * width + x) * 2
//                    
//                    // 垂直线: x 是 gridSpacing 的倍数
//                    let isVerticalLine = (x % gridSpacing == 0)
//                    
//                    // 水平线: y 是 gridSpacing 的倍数
//                    let isHorizontalLine = (y % gridSpacing == 0)
//                    
//                    if isVerticalLine && isHorizontalLine {
//                        // 交叉点：黄绿色或白色（可选，这里用绿色）
//                        bytes[byteOffset] = greenByte0
//                        bytes[byteOffset + 1] = greenByte1
//                    } else if isVerticalLine {
//                        // 垂直线：红色
//                        bytes[byteOffset] = redByte0
//                        bytes[byteOffset + 1] = redByte1
//                    } else if isHorizontalLine {
//                        // 水平线：绿色
//                        bytes[byteOffset] = greenByte0
//                        bytes[byteOffset + 1] = greenByte1
//                    } else {
//                        // 背景：黑色
//                        bytes[byteOffset] = blackByte0
//                        bytes[byteOffset + 1] = blackByte1
//                    }
//                }
//            }
//        }
//        
//        print("生成测试数据: \(width) x \(height), 网格间距: \(gridSpacing)")
//        print("  背景: 黑色")
//        print("  垂直线: 红色")
//        print("  水平线: 绿色")
//        print("总字节数: \(totalBytes)")
//        
//        return data
//    }
    
    func makeDetailedTestRGB3553Data(width: Int, height: Int) -> Data {
        let bytesPerPixel = 2
        let bytesPerRow = bytesPerPixel * width
        let totalBytes = bytesPerRow * height
        
        // 使用 Array 代替 unsafe 操作
        var bytes = [UInt8](repeating: 0, count: totalBytes)
        
        // RGB565 颜色定义
        struct Rgb565Color {
            let byte0: UInt8  // 低字节 GGGBBBBB
            let byte1: UInt8  // 高字节 RRRRRGGG
        }
        
        let colors: [String: Rgb565Color] = [
            "red":    Rgb565Color(byte0: 0x00, byte1: 0xF8),  // 0xF800
            "green":  Rgb565Color(byte0: 0xE0, byte1: 0x07),  // 0x07E0
            "blue":   Rgb565Color(byte0: 0x1F, byte1: 0x00),  // 0x001F
            "white":  Rgb565Color(byte0: 0xFF, byte1: 0xFF),  // 0xFFFF
            "black":  Rgb565Color(byte0: 0x00, byte1: 0x00),  // 0x0000
            "purple": Rgb565Color(byte0: 0x1F, byte1: 0xF8),  // 0xF81F
        ]
        
        // 修正黄色: R=31, G=63, B=0 -> 0xFFE0
        let yellowByte0: UInt8 = 0xE0
        let yellowByte1: UInt8 = 0xFF
        
        for y in 0..<height {
            for x in 0..<width {
                let byteOffset = (y * width + x) * 2
                
                // 主对角线（红色）
                if x == y {
                    bytes[byteOffset] = colors["red"]!.byte0
                    bytes[byteOffset + 1] = colors["red"]!.byte1
                }
                // 副对角线（蓝色）
                else if x == width - 1 - y {
                    bytes[byteOffset] = colors["blue"]!.byte0
                    bytes[byteOffset + 1] = colors["blue"]!.byte1
                }
                // 网格线（每5个像素画一条绿线）
                else if x % 5 == 0 || y % 5 == 0 {
                    bytes[byteOffset] = colors["green"]!.byte0
                    bytes[byteOffset + 1] = colors["green"]!.byte1
                }
                // 中心十字线
                else if x == width / 2 || y == height / 2 {
                    bytes[byteOffset] = yellowByte0
                    bytes[byteOffset + 1] = yellowByte1
                }
                // 背景（黑色）
                else {
                    bytes[byteOffset] = colors["black"]!.byte0
                    bytes[byteOffset + 1] = colors["black"]!.byte1
                }
            }
        }
        
        return Data(bytes)
    }
}
