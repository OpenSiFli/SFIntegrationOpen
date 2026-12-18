//
//  FileCacheManager.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/21.
//

import UIKit

class SFFileCacheManager: NSObject {
    static let share = SFFileCacheManager.init()
    private var fileList:Dictionary<String,String> = Dictionary<String,String>.init()
    override init() {
        
    }
    
    func isExistCacheOfUrl(_ url:String) -> Bool{
        let key = url.tr.md5;
        return fileList.keys.contains(key)
    }
    
    func add(url:String,value:String){
        let key = url.tr.md5
        if(!fileList.keys.contains(key)){
            fileList[key] = value
        }
    }
    
    func getCache(url:String) -> String?{
        let key = url.tr.md5
        if(fileList.keys.contains(key)){
            return fileList[key]
        }
        return nil
    }
}
