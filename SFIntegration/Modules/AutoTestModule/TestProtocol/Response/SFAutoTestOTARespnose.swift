//
//  SFAutoTestOTARespnose.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/19.
//

import UIKit

class SFAutoTestOTARespnose: SFAutoTestSimpleResponse {
    var taskId:String
    var sdkVersion:String
    var devCode:Int?
    var logUrl:String?
    init(state:SFAutoTestResponseState, taskId: String, sdkVersion: String) {
        self.sdkVersion = sdkVersion
        self.taskId = taskId
        super.init(state: state)
       
    }
    
    required init() {
        fatalError("init() has not been implemented")
    }
}
