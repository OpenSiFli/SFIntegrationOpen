//
//  FileListCell.swift
//  QBleOTA
//
//  Created by 秦晟哲 on 2021/6/8.
//

import UIKit

class FileListCell: UITableViewCell {

    @IBOutlet private weak var nameLabel: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.selectionStyle = .none
    }
    
    func set(name:String?){
        self.nameLabel.text = name
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
