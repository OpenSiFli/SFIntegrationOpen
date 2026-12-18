//
//  SFEzipOpttionView.swift
//  SFIntegration
//
//  Created by Sean on 2023/9/22.
//

import UIKit
import eZIPSDK



class SFEzipOptionView: UIView {

    @IBOutlet weak var rgbSeg: UISegmentedControl!
    @IBOutlet weak var colorSeg: UISegmentedControl!
    @IBOutlet weak var binSeg: UISegmentedControl!
    @IBOutlet weak var boardSeg: UISegmentedControl!

    let rgpOptions:Array<String> = ["RGB565","RGB565A","RGB888","RGB888A"]
    let colorTypeOptions:Array<Int> = [0,1]
    let binTypeOptions:Array<Int> = [0,1]
    let boardTypeOptions:Array<SFBoardType> = [.type55X,.type56X,.type52X]
    
    override class func awakeFromNib() {
        super.awakeFromNib()
    }
    
    @IBAction func onRgbSegValueChanged(_ sender: Any) {
       
    }
    
    @IBAction func onColorSegValueChanged(_ sender: Any) {
    }
    
    @IBAction func onBinSegValueChanged(_ sender: Any) {
    }
    
    @IBAction func onBoardSegValueChanged(_ sender: Any) {
    }
    
    public func rgbType() -> String{
        return rgpOptions[rgbSeg.selectedSegmentIndex]
    }
    
    public func colorType() -> Int{
        return colorTypeOptions[colorSeg.selectedSegmentIndex]
    }
    
    public func binType() -> Int{
        return binTypeOptions[binSeg.selectedSegmentIndex]
    }
    
    public func boardType() -> SFBoardType{
        return boardTypeOptions[boardSeg.selectedSegmentIndex]
    }
    
    public static func createView() -> SFEzipOptionView?{
        let view = Bundle.main.loadNibNamed("SFEzipOptionView", owner: self)?.first
        return view as? SFEzipOptionView;
    }
    
}
