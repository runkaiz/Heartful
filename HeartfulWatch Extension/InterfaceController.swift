//
//  InterfaceController.swift
//  HeartfulWatch Extension
//
//  Created by Runkai Zhang on 6/10/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import WatchKit
import Foundation


class InterfaceController: WKInterfaceController {

    @IBOutlet weak var table: WKInterfaceTable!

    @IBOutlet weak var lastSync: WKInterfaceLabel!
    
    override func awake(withContext context: Any?) {
        super.awake(withContext: context)
        
        // Configure interface objects here.
        let options = ["Stats", "Sync"]
        table.setNumberOfRows(options.count, withRowType: "NameRowControllerIdentifier")

        
        for (index, options) in options.enumerated() {
            let row = table.rowController(at: index) as! watchRowController
            row.setText(options: options)
        }
        
        lastSync.setText("5")
    }
    
    override func willActivate() {
        // This method is called when watch view controller is about to be visible to user
        super.willActivate()
    }
    
    override func didDeactivate() {
        // This method is called when watch view controller is no longer visible
        super.didDeactivate()
    }

}
