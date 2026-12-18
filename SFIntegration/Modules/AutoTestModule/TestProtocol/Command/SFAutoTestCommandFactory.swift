//
//  SFAutoTestCommandFactory.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/19.
//

import UIKit
import HandyJSON

class SFAutoTestCommandFactory: NSObject {
    static func makeCommand(msg:NSDictionary) -> SFAutoTestCommand?{
        if let cmd = SFAutoTestCommand.deserialize(from: msg){
            if cmd.type == .otaNorV2 {
                return SFAutoTestOTANorV2Task.deserialize(from: msg)
            }else if cmd.type == .otaNand {
                return SFAutoTestNandTask.deserialize(from: msg)
            }else if cmd.type == .watchFace {
                return SFAutoTestWatchFaceTask.deserialize(from: msg)
            }else {
                return cmd
            }
        }else{
            return nil;
        }
    }
    
    static func makeDictionaryFromData(_ data:Data) -> NSDictionary?{
        do{
            var msgi:NSDictionary? = try JSONSerialization.jsonObject(with: data) as? NSDictionary
            return msgi
        }catch{
            return nil
        }
    }
}
