//
//  SFLogTableViewCell.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/23.
//

import UIKit

protocol SFLogTableViewCellDelegate:NSObjectProtocol{
   func logTableViewCell(_ cell:SFLogTableViewCell, onSharBtnTouch:Any)
}

class SFLogTableViewCell: UITableViewCell {
    
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var shareBtn: UIButton!
    weak var delegate:SFLogTableViewCellDelegate?
    
    var model:SFLogFileModel?{
        didSet{
           
            nameLabel.text = model?.fileName
         
        }
    }

    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.shareBtn.backgroundColor = SFColor.mainBlueColor
        self.shareBtn.setTitleColor(.white, for: .normal)
        self.shareBtn.layer.masksToBounds = true;
        self.shareBtn.layer.cornerRadius = 10
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    @IBAction func onShareBtnTouch(_ sender: Any) {
        self.delegate?.logTableViewCell(self, onSharBtnTouch: sender)
    }
    
    
}
