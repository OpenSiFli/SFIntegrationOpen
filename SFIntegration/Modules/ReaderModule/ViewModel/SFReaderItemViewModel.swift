//
//  SFReaderItemViewModel.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/10.
//

import UIKit
import SifliReaderOCSDK
enum SFReadItemType:Int{
    case Log = 1
    case Asset = 2
    case Audio = 3
    case Mem = 4
    case HCI = 5
    case Metrics = 6
    case TxPower = 7
    case FirmwareInfo = 8
    case Watch = 9
}

class SFReaderItemViewModel: NSObject {
    var type:SFReadItemType
    var action:String
    var audioDumpTypeName:String?
    var audioDumpType:SFReaderAudioDumpType?
    init(type: SFReadItemType,action:String) {
        self.type = type
        self.action = action
    }
}


