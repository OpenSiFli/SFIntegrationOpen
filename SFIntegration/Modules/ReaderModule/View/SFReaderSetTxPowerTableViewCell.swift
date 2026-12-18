//
//  SFReaderSetTxPowerTableViewCell.swift
//  SFIntegration
//
//  Created by Sean on 2023/12/9.
//

import UIKit
protocol SFReaderSetTxPowerTableViewCellDelegate:NSObjectProtocol{
    func setTxPowerTableViewCell(_ cell:UITableViewCell,onSetBtnTouch:Any,type:UInt8,level:UInt8)
}

class SFReaderSetTxPowerTableViewCell: UITableViewCell {

    @IBOutlet var typeTextFiled: UITextField!
    
    @IBOutlet var levelTextFiled: UITextField!
    
    @IBOutlet weak var setBtn: UIButton!
    weak var delegate:SFReaderSetTxPowerTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.typeTextFiled.keyboardType = .numberPad
        self.levelTextFiled.keyboardType = .numberPad
        self.typeTextFiled.text = "0"
        self.levelTextFiled.text = "0"
        setBtnStyle(setBtn)
    }
    
    func setBtnStyle(_ btn:UIButton){
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 5
        btn.backgroundColor = SFColor.mainBlueColor
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    @IBAction func onSetBtnTouch(_ sender: Any) {
        if let typeStr = self.typeTextFiled.text, let levelStr = self.levelTextFiled.text{
            let type = UInt8.init(typeStr)
            let level = UInt8.init(levelStr)
            if(type != nil && level != nil){
                self.delegate?.setTxPowerTableViewCell(self, onSetBtnTouch: sender, type: type!, level: level!)
            }else{
                SVProgressHUD.showInfo(withStatus: "输入有误")
            }
           
        }else{
            SVProgressHUD.showInfo(withStatus: "请输入type,level")
        }
       
        
        
        
    }
    
}
