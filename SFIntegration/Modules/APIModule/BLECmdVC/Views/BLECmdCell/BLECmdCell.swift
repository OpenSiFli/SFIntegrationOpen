//
//  BLECmdCell.swift
//  BLEManagerSwiftDemo
//
//  Created by Qinsz on 2019/5/24.
//  Copyright © 2019年 Qinsz. All rights reserved.
//

import UIKit

class BLECmdCell: UITableViewCell {

    @IBOutlet weak var titleLabel: UILabel!
    
    var funcName:BLECmdName?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.backgroundColor = UIColor.white
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
