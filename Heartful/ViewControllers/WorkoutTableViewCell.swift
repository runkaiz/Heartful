//
//  WorkoutTableViewCell.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/29/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit

class WorkoutTableViewCell: UITableViewCell {
    
    @IBOutlet weak var title: UILabel!
    
    @IBOutlet weak var subtitle: UILabel!
    
    @IBOutlet weak var icon: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        icon.layer.cornerRadius = 20.0
        icon.layer.shadowColor = UIColor.gray.cgColor
        icon.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
        icon.layer.shadowRadius = 12.0
        icon.layer.shadowOpacity = 0.7
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
        
    }

}
