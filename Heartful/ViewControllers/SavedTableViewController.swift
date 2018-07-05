//
//  SavedTableViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 7/3/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import CloudKit
import SVProgressHUD
import SCLAlertView

class SavedTableViewController: UITableViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.tableView.reloadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.tableView.reloadData()
    }

    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return globalVariable.fetchedSavedWorkoutNames.count
    }
    
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80.0
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "savedCell", for: indexPath)

        cell.textLabel?.text = globalVariable.fetchedSavedWorkoutNames[indexPath.row]["title"]
        
        cell.detailTextLabel?.text = "\(globalVariable.fetchedSavedWorkoutNames[indexPath.row]["date"]!)"
        
        return cell
    }
    
    override func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]? {
        
        let edit = UITableViewRowAction(style: .normal , title: "Edit") { (action, indexPath) in
            
            globalVariable.row = indexPath.row
            self.performSegue(withIdentifier: "edit", sender: self)
        }
        
        edit.backgroundColor = UIColor.blue
        
        let delete = UITableViewRowAction(style: .normal, title: "Delete") {action, indexPath in
            
            let appearance = SCLAlertView.SCLAppearance(
            
                showCloseButton: false
            
            )
            
            let alert = SCLAlertView(appearance: appearance)
            
            let CONFIRM = alert.addTextField("Enter CONFIRM to confirm the delete action.")
            alert.addButton("Confirm", action: {
                if CONFIRM.text == "CONFIRM" {
                    
                    SVProgressHUD.show()
                    DispatchQueue.global(qos: .default).async(execute: {
                        // time-consuming task
                        
                        let recordID = globalVariable.fetchedSavedWorkoutIDs[indexPath.row]
                        
                        let container = CKContainer.default()
                        let privateDB = container.privateCloudDatabase
                        
                        privateDB.delete(withRecordID: recordID) { (recordID, error) -> Void in
                            guard let recordID = recordID else {
                                print("Error deleting record: ", error!)
                                return
                            }
                            //print("Successfully deleted record: ", recordID.recordName)
                        }
                        
                        // Fetch the record from the database
                        globalVariable.fetchedSavedWorkoutNames = []
                        globalVariable.fetchedSavedWorkoutIDs = []
                        let predicate = NSPredicate(value: true)
                        let query = CKQuery(recordType: "Workout", predicate: predicate)
                        let operation = CKQueryOperation(query: query)
                        
                        var workoutRecords: [CKRecord] = []
                        
                        operation.recordFetchedBlock = { record in
                            
                            workoutRecords.append(record)
                            globalVariable.fetchedSavedWorkoutIDs.append(record.recordID)
                        }
                        
                        operation.queryCompletionBlock = { cursor, error in
                            
                            globalVariable.fetchedSavedWorkoutNames = workoutRecords
                            
                            DispatchQueue.main.async {
                                self.tableView.reloadData()
                            }
                        }
                        
                        CKContainer.default().privateCloudDatabase.add(operation)
                        
                        DispatchQueue.main.async(execute: {
                            SVProgressHUD.dismiss()
                        })
                    })
                }
            })
            
            alert.addButton("Cancel", action: {
            })
            
            _ = alert.showWarning("Warning", subTitle: "You are deleting an record, this action cannot be recovered.")
        }
        
        delete.backgroundColor = UIColor.red
        
        return [delete, edit]
    }
    
    @IBAction func reload(_ sender: Any) {
        
        SVProgressHUD.show()
        SVProgressHUD.setDefaultStyle(SVProgressHUDStyle.light)
        
        DispatchQueue.global(qos: .default).async(execute: {
            // time-consuming task
            // Fetch the record from the database
            globalVariable.fetchedSavedWorkoutNames = []
            globalVariable.fetchedSavedWorkoutIDs = []
            let predicate = NSPredicate(value: true)
            let query = CKQuery(recordType: "Workout", predicate: predicate)
            let operation = CKQueryOperation(query: query)
            
            var workoutRecords: [CKRecord] = []
            
            operation.recordFetchedBlock = { record in
                
                workoutRecords.append(record)
                globalVariable.fetchedSavedWorkoutIDs.append(record.recordID)
            }
            
            operation.queryCompletionBlock = { cursor, error in
                
                globalVariable.fetchedSavedWorkoutNames = workoutRecords
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            }
            
            CKContainer.default().privateCloudDatabase.add(operation)
            DispatchQueue.main.async(execute: {
                SVProgressHUD.dismiss()
            })
        })

    }
}
