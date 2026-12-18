//
//  SFAutoTestCommand.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/19.
//

import UIKit
import HandyJSON
enum SFAutoTestCommandType:String,HandyJSONEnum{
    case queryState = "query_state"
    case stopAll = "stop_all"
    case otaNorV2 = "ota_nor_v2"
    case otaNand = "ota_nand"
    case watchFace = "watchface"
}

class SFAutoTestCommand: HandyJSON {
    var type:SFAutoTestCommandType?
    var taskId:String?
    required init(){
        
    }
    
    open func desc() -> String{
        if let json = self.toJSONString(){
            return json
        }else {
            return ""
        }
    }
    
   
}
