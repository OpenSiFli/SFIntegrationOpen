//
//  SFReaderItemTableViewCell.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/10.
//

import UIKit
protocol SFReaderItemTableViewCellDelegate:NSObjectProtocol{
    func readerItemTableViewCell(_ cell:SFReaderItemTableViewCell, onOptionBtnTouch:Any,opton:Bool)
    func readerItemTableViewCell(_ cell:SFReaderItemTableViewCell, onGetBtnTouch:Any)
    func readerItemTableViewCell(_ cell:SFReaderItemTableViewCell, onClearBtnTouch:Any)
    func readerItemTableViewCell(_ cell:SFReaderItemTableViewCell, onShareBtnTouch:Any)
}

class SFReaderItemTableViewCell: UITableViewCell {
    var model:SFReaderItemViewModel?{
        didSet{
            self.actionLabel.text = model?.action
            if let type1 = model?.type {
                self.hideForMetrics(type: type1)
            }else{
                self.hideForMetrics(type: .Log)
            }
           
        }
    }

    @IBOutlet weak var clearBtn: UIButton!
    @IBOutlet weak var getBtn: UIButton!
    @IBOutlet weak var optionBtn: UIButton!
    @IBOutlet weak var actionLabel: UILabel!
    
    @IBOutlet weak var offBtn: UIButton!
    @IBOutlet weak var shareBtn: UIButton!
    
    weak var delegate:SFReaderItemTableViewCellDelegate?
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        setBtnStyle(optionBtn)
        setBtnStyle(getBtn)
        setBtnStyle(clearBtn)
        setBtnStyle(offBtn)
        setBtnStyle(shareBtn)
        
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
    
    @IBAction func onCmdBtnTouch(_ sender: Any) {
        self.delegate?.readerItemTableViewCell(self, onGetBtnTouch: sender)
    }
    
    
    @IBAction func onOptionBtnTouch(_ sender: Any) {
      
        self.delegate?.readerItemTableViewCell(self, onOptionBtnTouch: sender,opton: true)
        
    }
    
    @IBAction func onOffBtnTouch(_ sender: Any) {
        self.delegate?.readerItemTableViewCell(self, onOptionBtnTouch: sender,opton: false)
    }
    
    
    @IBAction func onClearBtnTouch(_ sender: Any) {
        self.delegate?.readerItemTableViewCell(self, onClearBtnTouch: sender)
    }
    
    @IBAction func onShareBtnTouch(_ sender: Any) {
        self.delegate?.readerItemTableViewCell(self, onShareBtnTouch: sender)
    }
    
    private func hideForMetrics(type:SFReadItemType){
        shareBtn.isHidden = false;
        if(type == .Metrics){
            optionBtn.isHidden = true;
            offBtn.isHidden = true;
            clearBtn.isHidden = true;
            getBtn.isHidden = false;
        }else if(type == .FirmwareInfo){
            optionBtn.isHidden = true;
            offBtn.isHidden = true;
            clearBtn.isHidden = true;
            getBtn.isHidden = false;
            shareBtn.isHidden = true;
        }else{
            optionBtn.isHidden = false;
            offBtn.isHidden = false;
            clearBtn.isHidden = false;
            getBtn.isHidden = false;
        }
       
    }
    
    
}
