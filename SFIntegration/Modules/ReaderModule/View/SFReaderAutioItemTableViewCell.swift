//
//  SFReaderAutioItemTableViewCell.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/11.
//

import UIKit
import SifliReaderOCSDK

protocol SFReaderAutioItemTableViewCellDelegate:NSObjectProtocol{
    func autioItemTableViewCell(_ cell:SFReaderAutioItemTableViewCell, onOnBtnTouch:Any)
    func autioItemTableViewCell(_ cell:SFReaderAutioItemTableViewCell, onTypeBtnTouch:Any)
    func autioItemTableViewCell(_ cell:SFReaderAutioItemTableViewCell, onSendCmdBtnTouch:Any,cmd:String)
    func autioItemTableViewCell(_ cell:SFReaderAutioItemTableViewCell, onDelayBtnTouch:Any,delay:Int)
    func autioItemTableViewCell(_ cell:SFReaderAutioItemTableViewCell, onClearBtnTouch:Any)
    func autioItemTableViewCell(_ cell:SFReaderAutioItemTableViewCell, onGetBtnTouch:Any)
    func autioItemTableViewCell(_ cell:SFReaderAutioItemTableViewCell, onShareBtnTouch:Any)
}

class SFReaderAutioItemTableViewCell: UITableViewCell,LMJDropdownMenuDataSource,LMJDropdownMenuDelegate  {

    @IBOutlet weak var onBtn: UIButton!
    @IBOutlet weak var typeBtn: UIButton!
    
    @IBOutlet weak var sendCmdBtn: UIButton!
    @IBOutlet weak var sendCmdTextField: UITextField!
    @IBOutlet weak var delayTextField: UITextField!
    @IBOutlet weak var delayBtn: UIButton!
    @IBOutlet weak var clearBtn: UIButton!
    @IBOutlet weak var getBtn: UIButton!
    @IBOutlet weak var shareBtn: UIButton!
    
    
    let menu = LMJDropdownMenu.init()
    weak var delegate:SFReaderAutioItemTableViewCellDelegate?
    private var dataSource:Array<SFReaderAutioDumpTypeItem> = Array<SFReaderAutioDumpTypeItem>.init()
    
    var model:SFReaderItemViewModel?{
        didSet{
            self.typeBtn .setTitle(model?.audioDumpTypeName, for: .normal)
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.setBtnStyle(onBtn)
        self.setBtnStyle(sendCmdBtn)
        self.setBtnStyle(delayBtn)
        
        self.setBtnStyle(clearBtn)
        self.setBtnStyle(getBtn)
        self.setBtnStyle(shareBtn)
        
        self.makeMenuDataSource()
        self.configMenu()
      
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func configMenu(){
        menu.dataSource = self
        menu.delegate = self
        menu.layer.borderColor  = UIColor.white.cgColor;
        menu.layer.borderWidth  = 1;
        menu.layer.cornerRadius = 3;
        menu.title = "<DUMP_TYPE>";
        menu.titleFont = UIFont.systemFont(ofSize: 10)
        menu.optionFont = UIFont.systemFont(ofSize: 10)
        menu.titleColor = .white
        menu.titleBgColor = .systemBlue
        menu.titleAlignment  = .left;
        
        menu.optionTextColor = .white
        menu.optionBgColor = .systemBlue
        menu.optionTextAlignment  = .center
        menu.optionsListLimitHeight = 200
        self.contentView.addSubview(menu)
        
        self.menu.snp.makeConstraints { make in
            make.edges.equalTo(self.typeBtn)
        }
        self.typeBtn.isHidden = true
    }
    
    private func makeMenuDataSource(){
        self.dataSource.removeAll()
        let downLink = SFReaderAutioDumpTypeItem.init(name: "DOWLINK", value: .DOWLINK)
        self.dataSource.append(downLink)
        
        let DOWLINK_AGC = SFReaderAutioDumpTypeItem.init(name: "DOWLINK_AGC", value: .DOWLINK_AGC)
        self.dataSource.append(DOWLINK_AGC)
        
        let AUDPRC = SFReaderAutioDumpTypeItem.init(name: "AUDPRC", value: .AUDPRC)
        self.dataSource.append(AUDPRC)
        
        let DC_OUTPUT = SFReaderAutioDumpTypeItem.init(name: "DC_OUTPUT", value: .DC_OUTPUT)
        self.dataSource.append(DC_OUTPUT)
        
        let RAMP_IN_OUTPUT = SFReaderAutioDumpTypeItem.init(name: "RAMP_IN_OUTPUT", value: .RAMP_IN_OUTPUT)
        self.dataSource.append(RAMP_IN_OUTPUT)
        
        let AECM_INPUT1 = SFReaderAutioDumpTypeItem.init(name: "AECM_INPUT1", value: .AECM_INPUT1)
        self.dataSource.append(AECM_INPUT1)
        
        let AECM_INPUT2 = SFReaderAutioDumpTypeItem.init(name: "AECM_INPUT2", value: .AECM_INPUT2)
        self.dataSource.append(AECM_INPUT2)
        
        let AECM_OUTPUT = SFReaderAutioDumpTypeItem.init(name: "AECM_OUTPUT", value: .AECM_OUTPUT)
        self.dataSource.append(AECM_OUTPUT)
        
        let ANC_OUTPUT = SFReaderAutioDumpTypeItem.init(name: "ANC_OUTPUT", value: .ANC_OUTPUT)
        self.dataSource.append(ANC_OUTPUT)
        
        let AGC_OUTPUT = SFReaderAutioDumpTypeItem.init(name: "AGC_OUTPUT", value: .AGC_OUTPUT)
        self.dataSource.append(AGC_OUTPUT)
        
        let RAMP_OUT_OUTPUT = SFReaderAutioDumpTypeItem.init(name: "RAMP_OUT_OUTPUT", value: .RAMP_OUT_OUTPUT)
        self.dataSource.append(RAMP_OUT_OUTPUT)
    }
    
    func setBtnStyle(_ btn:UIButton){
        btn.layer.masksToBounds = true
        btn.layer.cornerRadius = 5
        btn.backgroundColor = SFColor.mainBlueColor
    }
    
    @IBAction func onTypeBtnTouch(_ sender: Any) {
        self.delegate?.autioItemTableViewCell(self, onTypeBtnTouch: sender)
    }
    
    
    @IBAction func onOnBtnTouch(_ sender: Any) {
        self.delegate?.autioItemTableViewCell(self, onOnBtnTouch: sender)
    }
    
    @IBAction func onSendBtnTouch(_ sender: Any) {
        if let cmd = self.sendCmdTextField.text {
            self.delegate?.autioItemTableViewCell(self, onSendCmdBtnTouch: sender, cmd: cmd)
        }
       
    }
    
    @IBAction func onDelayBtnTouch(_ sender: Any) {
        if let delayTxt = self.delayTextField.text {
            if let delay = Int(delayTxt) {
                self.delegate?.autioItemTableViewCell(self, onDelayBtnTouch: sender, delay: delay)
            }
        }
    }
    
    @IBAction func onClearBtnTouch(_ sender: Any) {
        self.delegate?.autioItemTableViewCell(self, onClearBtnTouch: sender)
    }
    
    @IBAction func onGetBtnTouch(_ sender: Any) {
        self.delegate?.autioItemTableViewCell(self, onGetBtnTouch: sender)
    }
    
    @IBAction func onShareBtnTouch(_ sender: Any) {
        self.delegate?.autioItemTableViewCell(self, onShareBtnTouch: sender)
    }
    
    
    func numberOfOptions(in menu: LMJDropdownMenu) -> UInt {
        return UInt(dataSource.count)
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, heightForOptionAt index: UInt) -> CGFloat {
        return menu.frame.height
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, titleForOptionAt index: UInt) -> String {
        let item = dataSource[Int(index)]
        return item.name
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, didSelectOptionAt index: UInt, optionTitle title: String) {
        let item = dataSource[Int(index)]
        model?.audioDumpType = item.value
        model?.audioDumpTypeName = item.name
    }

}
