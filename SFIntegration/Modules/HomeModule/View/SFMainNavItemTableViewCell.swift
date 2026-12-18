//
//  SFMainNavItemTableViewCell.swift
//  SFIntegration
//
//  Created by congqiang on 2026/12/8.
//

import UIKit

class SFMainNavItemTableViewCell: UITableViewCell {

    static let reuseIdentifier = "SFMainNavItemTableViewCell"

    func configure(with item: SFMainNavItem) {
        var content = defaultContentConfiguration()
        content.text = item.name
        content.secondaryText = item.desc.isEmpty ? nil : item.desc
        content.secondaryTextProperties.numberOfLines = 0
        contentConfiguration = content
    }
}
