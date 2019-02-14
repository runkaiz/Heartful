//
//  BlogCollectionViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 1/16/19.
//  Copyright © 2019 Runkai Zhang. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialCards
import Kingfisher

private let reuseIdentifier = "Cell"

class BlogCollectionViewController: UICollectionViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    // MARK: UICollectionViewDataSource

    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        return globalVariable.blogData.count
    }


    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 1
    }

    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "Cell", for: indexPath) as! BlogCollectionViewCell
        cell.isSelectable = false
        
        cell.backgroundColor = UIColor.white
        cell.setShadowColor(#colorLiteral(red: 0.528583765, green: 0, blue: 1, alpha: 0.45), for: .highlighted)
        cell.setShadowColor(#colorLiteral(red: 0.528583765, green: 0, blue: 1, alpha: 0.45), for: .normal)
        cell.setShadowColor(#colorLiteral(red: 0.528583765, green: 0, blue: 1, alpha: 0.45), for: .selected)
        cell.setShadowElevation(ShadowElevation(rawValue: 6), for: .normal)
        cell.setShadowElevation(ShadowElevation(rawValue: 6), for: .highlighted)
        cell.setShadowElevation(ShadowElevation(rawValue: 6), for: .selected)
        cell.cornerRadius = 25
        if globalVariable.blogData[indexPath.section].fields["textColorBlack"] as! Bool == false {
            cell.labels.textColor = UIColor.white
        } else {
            cell.labels.textColor = UIColor.black
        }
        cell.labels.text = globalVariable.blogData[indexPath.section].fields["subTitle"] as? String
        
        if globalVariable.blogData[indexPath.row].fields["image"] != nil {
            let url = URL(string: globalVariable.blogData[indexPath.row].fields["image"] as! String)
            cell.image.kf.setImage(with: url)
        }
        
        return cell
    }
    
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        status.section = indexPath.section
        status.row = indexPath.row
        
        self.performSegue(withIdentifier: "details", sender: self)
    }
}
