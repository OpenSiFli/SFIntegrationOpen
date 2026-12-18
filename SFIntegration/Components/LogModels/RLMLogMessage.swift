//
//  RLMLogMessage.swift
//  QBleOTA
//
//  Created by 秦晟哲 on 2021/6/11.
//

import Foundation
//import Realm

//class RLMLogMessage: RLMObject {
//
//    @objc dynamic var primary:String = ""
//    @objc dynamic var modulName:String = ""
//    @objc dynamic var time:TimeInterval = 0
//    @objc dynamic var fileName:String = ""
//    @objc dynamic var funcName:String = ""
//    @objc dynamic var lineNum:Int = 0
//    @objc dynamic var message:String = ""
//
//    @objc func formattedTime() -> String{
//        let formatter = DateFormatter.init()
//        formatter.dateFormat = "HH:mm:ss+SSS"
//        let date = Date.init(timeIntervalSince1970: time)
//        let timeStr = formatter.string(from: date) + "毫秒"
//        return timeStr
//    }
//
//    @objc func consoleDes() -> String{
//
//        let str = NSString.init(string: fileName)
//        str.replacingOccurrences(of: ".swift", with: "")
//
//
//        let timeDes = formattedTime()
//        let des = "[\(modulName)] \(timeDes) \(fileName)第\(lineNum)行:\n\(message)"
//
//        return des
//    }
//
//    override static func primaryKey() -> String?{
//        return "primary"
//    }
//
//}
