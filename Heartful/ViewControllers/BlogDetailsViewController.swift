//
//  BlogDetailsViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 1/30/19.
//  Copyright © 2019 Runkai Zhang. All rights reserved.
//

import UIKit

class BlogDetailsViewController: UIViewController {

    @IBOutlet var articleTitle: UILabel!
    @IBOutlet var content: UITextView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        articleTitle.text = globalVariable.blogData[status.section].fields["title"] as? String
        content.text = globalVariable.blogData[status.section].fields["content"] as? String
    }

}
