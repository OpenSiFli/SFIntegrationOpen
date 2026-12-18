//
//  SFAutoTestWatchFaceResponse.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/21.
//

import UIKit

class SFAutoTestWatchFaceResponse: SFAutoTestSimpleResponse {
    var taskId:String
    var sdkVersion:String
    var devCode:Int?
    var logUrl:String?
    
    init(state:SFAutoTestResponseState, taskId: String, sdkVersion: String) {
        self.taskId = taskId
        self.sdkVersion = sdkVersion
        super.init(state: state)
    }
    
    required init() {
        fatalError("init() has not been implemented")
    }
}
