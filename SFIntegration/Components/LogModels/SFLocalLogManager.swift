//
//  SFLocalLogManager.swift
//  SFIntegration
//  将日志写入文件系统备查
//  Created by Sean on 2023/8/23.
//

import UIKit
//import SifliCore

class SFLocalLogManager: NSObject {
    static let share = SFLocalLogManager.init()
//    var dataSource = Array<String>.init()
//    var filePath:String
    override init() {
//        let timeComponent = Date().yyyyMMddHHmmss
//        filePath = FolderHelper.LogRootPath().appending("/\(timeComponent).txt")
    }
    
//    func addLog(_ msg:String){
//
//        self.dataSource.append(msg)
//    }
    
    func allLogFile() -> Array<String>{
      
        let rootPath:URL = URL.init(fileURLWithPath: FolderHelper.LogRootPath())
        let fileManager = FileManager.default
        var filePathArray = Array<String>.init()
        let contents = fileManager.enumerator(atPath: rootPath.path)!
        while let content = contents.nextObject(){
            guard let s =  content as? String else{
                return filePathArray
            }
            var isDir = ObjCBool.init(false)
            let filePath = rootPath.appendingPathComponent(s).path
            fileManager.fileExists(atPath: filePath, isDirectory: &isDir)
            if isDir.boolValue == false{
//                NSLog("logfile:%@", s)
                filePathArray.append(filePath)
            }
        }
        return filePathArray
    }
}
