//
//  EditViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 7/4/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import CloudKit
import SVProgressHUD
import SCLAlertView

class EditViewController: UIViewController {

    let container = CKContainer.default
    var privateDatabase: CKDatabase?
    var currentRecord: CKRecord?
    var recordZone: CKRecordZone?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        privateDatabase = container().privateCloudDatabase
        recordZone = CKRecordZone(zoneName: "_defaultZone")
    }

    @IBOutlet weak var textInput: UITextField!
    
    @IBAction func save(_ sender: Any) {
        
        SVProgressHUD.show()
        DispatchQueue.global(qos: .default).async(execute: {
            // time-consuming task
            
            let predicate = NSPredicate(format: "TRUEPREDICATE")
            
            let query = CKQuery(recordType: "Workout", predicate: predicate)
            
            self.privateDatabase?.perform(query, inZoneWith: self.recordZone?.zoneID,
                                     completionHandler: ({results, error in
                                        
                                        if (error != nil) {
                                            DispatchQueue.main.async() {
                                                print(error)
                                            }
                                        } else {
                                            if results!.count > 0 {
                                                
                                                let record = results![0]
                                                self.currentRecord = record
                                                
                                                if let record = self.currentRecord {
                                                    
                                                    DispatchQueue.main.async {
                                                        record.setObject(self.textInput.text as CKRecordValue?,
                                                                         forKey: "title")
                                                    }
                                                    
                                                    self.privateDatabase?.save(record, completionHandler:
                                                        ({returnRecord, error in
                                                            if let err = error {
                                                                DispatchQueue.main.async() {
                                                                    print(error!)
                                                                }
                                                            } else {
                                                                DispatchQueue.main.async() {
                                                                    
                                                                }
                                                            }
                                                        }))
                                                    
                                                    DispatchQueue.main.async {
                                                        self.performSegue(withIdentifier: "done", sender: self)
                                                    }
                                                    
                                                } else {
                                                    
                                                }
                                                
                                            } else {
                                                DispatchQueue.main.async() {
                                                    
                                                }
                                            }
                                        }
                                     }))
            
            DispatchQueue.main.async(execute: {
                SVProgressHUD.dismiss()
            })
        })

    }
}
