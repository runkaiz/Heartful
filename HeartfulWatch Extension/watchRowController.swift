//
//  watchRowController.swift
//  ExampleWatchApp WatchKit Extension
//
//  Created by Apple on 6/8/18.
//  Copyright © 2018 Apple. All rights reserved.
//

import WatchKit

class watchRowController: NSObject {
    
    @IBOutlet weak var label: WKInterfaceLabel!
    
    func setText(options: String) {
        label.setText(options)
    }
    
}
