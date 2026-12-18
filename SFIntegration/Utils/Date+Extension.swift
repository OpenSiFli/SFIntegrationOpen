//
//  Date+Extension.swift
//  SifliCore
//
//  Created by Sean on 2023/8/11.
//

import Foundation
public extension Date {
    
    /// 获取当前 秒级 时间戳 - 10位
    var timeStamp : String {
        let timeInterval: TimeInterval = self.timeIntervalSince1970
        let timeStamp = Int(timeInterval)
        return "\(timeStamp)"
    }
    
    var yyyyMMddHHmmss : String{
        let formatter = DateFormatter()
        formatter.locale = Locale.init(identifier: "zh_CN")
        formatter.dateFormat = "yyyyMMdd_HH:mm:ss"
        let date = formatter.string(from: self)
        return date
    }
}
