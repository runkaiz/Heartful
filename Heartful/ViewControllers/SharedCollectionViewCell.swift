//
//  SharedCollectionViewCell.swift
//  Heartful
//
//  Created by Runkai Zhang on 1/10/19.
//  Copyright © 2019 Runkai Zhang. All rights reserved.
//

import UIKit

class SharedCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet var title: UILabel!
    @IBOutlet var name: UILabel!
    
    override func awakeFromNib() {
        self.layer.cornerRadius = 20
        self.layer.shadowColor = UIColor.white.cgColor
        self.layer.shadowOffset = CGSize(width: 0.0, height: 2.0)
        self.layer.shadowRadius = 7.0
        self.layer.shadowOpacity = 0.7
        self.layer.borderColor = UIColor.white.cgColor
        self.layer.borderWidth = 2;
    }
}
