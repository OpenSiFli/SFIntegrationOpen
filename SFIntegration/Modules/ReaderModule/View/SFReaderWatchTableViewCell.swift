//
//  SFReaderWatchTableViewCell.swift
//  SFIntegration
//
//  Created by congqiang on 2026/11/12.
//

import UIKit

protocol SFReaderWatchTableViewCellDelegate:NSObjectProtocol{
   
    func watchTableViewCell(_ cell:SFReaderWatchTableViewCell, onSendCmdBtnTouch:Any,cmd:String)
   
}

class SFReaderWatchTableViewCell: UITableViewCell {

  
    @IBOutlet weak var cmdTextField: UITextField!
    
    @IBOutlet weak var sendBtn: UIButton!
    weak var delegate:SFReaderWatchTableViewCellDelegate?
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

       
    }
    
    @IBAction func onSendBtnTouch(_ sender: Any) {
        if let cmd = self.cmdTextField.text {
            self.delegate?.watchTableViewCell(self, onSendCmdBtnTouch: sender, cmd: cmd)
        }
    }
}
