//
//  SFAutoTestQueryStateResponse.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/22.
//

import UIKit

class SFAutoTestQueryStateResponse: SFAutoTestResponse {
    var runing:Bool
    var taskId:String?
    
    init(runing: Bool, taskId: String? = nil) {
        self.runing = runing
        self.taskId = taskId
       
        super.init(state: .success)
        self.requestType = .queryState
    }
    
    required init() {
        fatalError("init() has not been implemented")
    }
}
