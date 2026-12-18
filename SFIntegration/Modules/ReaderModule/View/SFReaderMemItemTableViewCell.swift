//
//  SFReaderMemItemTableViewCell.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/11.
//

import UIKit
protocol SFReaderMemItemTableViewCellDelegate:NSObjectProtocol{
    func memItemTableViewCell(_ cell:SFReaderMemItemTableViewCell, onMemGetBtnTouch:Any,addr:String)
    func memItemTableViewCell(_ cell:SFReaderMemItemTableViewCell, onSetBtnTouch:Any,addr:String,value:String)
}

class SFReaderMemItemTableViewCell: UITableViewCell {

    @IBOutlet weak var catLabel: UILabel!
    @IBOutlet weak var memGetInputTextField: UITextField!
    @IBOutlet weak var memGetBtn: UIButton!
    @IBOutlet weak var memSetAddrTextField: UITextField!
    @IBOutlet weak var setBtn: UIButton!
    
    @IBOutlet weak var memSetValueTextField: UITextField!
    
    weak var delegate:SFReaderMemItemTableViewCellDelegate?
    
    var model:SFReaderItemViewModel?{
        didSet{
            self.catLabel.text = model?.action
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        setBtnStyle(memGetBtn)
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
    
    @IBAction func onMemGetBtnTouch(_ sender: Any) {
        if let addr = memGetInputTextField.text {
            if(addr.isEmpty){
                return
            }
            self.delegate?.memItemTableViewCell(self, onMemGetBtnTouch: sender, addr: addr)
        }
        
    }
    
    @IBAction func onSetBtnTouch(_ sender: Any) {
        
        let addr = memSetAddrTextField.text
        let value = memSetValueTextField.text
        if(addr == nil || value == nil){
            SVProgressHUD.showInfo(withStatus: "请输入Address 和 Value")
            return
        }
        
        if(addr!.isEmpty || value!.isEmpty){
            SVProgressHUD.showInfo(withStatus: "请输入Address 和 Value")
            return
        }
        
        self.delegate?.memItemTableViewCell(self, onSetBtnTouch: sender, addr: addr!, value: value!)
    }
    
}
