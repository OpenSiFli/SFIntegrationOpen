//
//  SFReaderAutioDumpTypeItem.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/12.
//

import UIKit
import SifliReaderOCSDK

class SFReaderAutioDumpTypeItem: NSObject {
    var name:String
    var value:SFReaderAudioDumpType
    
    init(name: String, value: SFReaderAudioDumpType) {
        self.name = name
        self.value = value
    }

}
