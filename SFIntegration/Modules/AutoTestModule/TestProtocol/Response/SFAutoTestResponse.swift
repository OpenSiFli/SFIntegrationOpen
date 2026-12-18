//
//  SFAutoTestResponse.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/19.
//

import UIKit
import HandyJSON

enum SFAutoTestResponseState:String,HandyJSONEnum{
    case success = "success"
    case cancel = "cancel"
    case fail = "fail"
//    case runing = "runing"
}
class SFAutoTestResponse: HandyJSON {
    required init() {
        fatalError("init() has not been implemented")
    }
    var requestType:SFAutoTestCommandType?
    var state:SFAutoTestResponseState
    var deviceId:String?
    init(state: SFAutoTestResponseState) {
        self.state = state
        self.deviceId = SFAutoTestDevice.deviceId()
    }
}

class SFAutoTestSimpleResponse:SFAutoTestResponse{
    var msg:String?
    var error:String?
}
