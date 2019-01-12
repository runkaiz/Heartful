//
//  SavedTableViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 7/3/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import CloudKit
import SCLAlertView
import HealthKit
import AudioToolbox
import TableViewReloadAnimation

class SavedTableViewController: UITableViewController {
    
    let container = CKContainer(identifier: "iCloud.xyz.runkaizhang.Heartful")
    var privateDatabase: CKDatabase?
    var currentRecord: CKRecord?
    var recordZone: CKRecordZone?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        privateDatabase = container.privateCloudDatabase
        recordZone = CKRecordZone(zoneName: "_defaultZone")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(true)
        
        tableView.reloadData(with: .spring(duration: 0.45, damping: 0.65, velocity: 1, direction: .top(useCellsFrame: false), constantDelay: 0))
    }
    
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
        
        let startDate = globalVariable.startDates[indexPath.row]
        let endDate = globalVariable.endDates[indexPath.row]
        
        let share = UITableViewRowAction(style: .normal, title: "Share") {action, index in
            
            DispatchQueue.main.async {
                WorkoutTableViewController().fetchHeartWorkoutRateData(startDate: startDate, endDate: endDate, row: indexPath.row, simple: true, sender: self)
            }
        }
        
        let edit = UITableViewRowAction(style: .normal , title: "Edit") { (action, indexPath) in
            let alert = SCLAlertView()
            let result = alert.addTextField()
            alert.addButton("Save", action: {
                self.editName(newName: result.text!)
            })
            alert.showEdit("Edit name", subTitle: "Please enter the new name below")
        }
        
        share.backgroundColor = UIColor.green
        edit.backgroundColor = UIColor.blue
        
        let delete = UITableViewRowAction(style: .destructive, title: "Delete") {action, indexPath in
            
            let appearance = SCLAlertView.SCLAppearance(
                showCloseButton: false
            )
            
            let alert = SCLAlertView(appearance: appearance)
            
            let CONFIRM = alert.addTextField("Enter CONFIRM to confirm the delete action.")
            alert.addButton("Confirm", action: {
                if CONFIRM.text == "CONFIRM" {
                    
                    DispatchQueue.global(qos: .default).async(execute: {
                        // time-consuming task
                        
                        let recordID = globalVariable.fetchedSavedWorkoutIDs[indexPath.row]
                        
                        let container = CKContainer(identifier: "iCloud.xyz.runkaizhang.Heartful")
                        let privateDB = container.privateCloudDatabase
                        
                        privateDB.delete(withRecordID: recordID) { (recordID, error) -> Void in
                            guard recordID != nil else {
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
                                self.reloadTable()
                            }
                        }
                        
                        CKContainer(identifier: "iCloud.xyz.runkaizhang.Heartful").privateCloudDatabase.add(operation)
                    })
                } else {
                    
                    let impact = UINotificationFeedbackGenerator()
                    impact.notificationOccurred(.error)
                    self.view.shake()
                }
            })
            
            alert.addButton("Cancel", action: {
            })
            
            _ = alert.showWarning("Warning", subTitle: "You are deleting an record, this action cannot be recovered.")
        }
        
        return [delete, edit, share]
    }
    
    @IBAction func reload(_ sender: Any) {
        reloadTable()
    }
    
    private func reloadTable() {
        DispatchQueue.global(qos: .default).async(execute: {
            // time-consuming task
            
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
                
                //print(workoutRecords)
                globalVariable.fetchedSavedWorkoutNames = workoutRecords
                
                DispatchQueue.main.async {
                    self.tableView.reloadData(with: .spring(duration: 0.45, damping: 0.65, velocity: 1, direction: .top(useCellsFrame: false), constantDelay: 0))
                }
            }
            
            CKContainer(identifier: "iCloud.xyz.runkaizhang.Heartful").privateCloudDatabase.add(operation)
        })
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        DispatchQueue.global(qos: .default).async(execute: {
            // time-consuming task
            let bpmDuringWorkout = globalVariable.fetchedSavedWorkoutNames[indexPath.row]["information"]
            
            globalVariable.bpmDuringWorkout = []
            globalVariable.bpmDuringWorkout = bpmDuringWorkout as! [Int]
            
            self.fetchRestingHeartRateData(date: globalVariable.fetchedSavedWorkoutNames[indexPath.row]["date"]!, bpmDuringWorkout: bpmDuringWorkout)
            globalVariable.row = indexPath.row
        })

    }
    
    private func fetchRestingHeartRateData(date: Date, bpmDuringWorkout: __CKRecordObjCValue?) {
        //print("Fetching resting heart rate data")
        
        let endDate = date
        
        let calendar = NSCalendar.current
        
        let startDate = calendar.date(byAdding: .day, value: -1, to: endDate)
        
        let predicate = HKSampleQuery.predicateForSamples(withStart: startDate, end: endDate)
        
        let restingHeartRate = HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.restingHeartRate)!
        
        let query = HKStatisticsQuery.init(quantityType: restingHeartRate, quantitySamplePredicate: predicate, options: []) { (query, samples, error) in
            
            if let quantity = samples?.sumQuantity() {
                let unit = HKUnit.joule()
                globalVariable.restingHeartRate = quantity.doubleValue(for: unit)
                //print(globalVariable.restingHeartRate)
            }
            
            globalVariable.outOfZone = 0
            globalVariable.numberOfRestingHeartRate = 0
            globalVariable.stableHeartRate = 0
            globalVariable.numberOfDanger = 0
            globalVariable.noRecentWorkoutHeartRate = false
            
            self.calcTimesOfStable(bpmDuringWorkout: bpmDuringWorkout)
        }
        
        HealthKitManager.healthStore.execute(query);
        //print("Data successfully fetched")
    }
    
    private func calcTimesOfStable(bpmDuringWorkout: __CKRecordObjCValue?) {
        
        let bpm = bpmDuringWorkout as! [Int]
        
        let totalCount = bpm.count - 1
        
        var counter = 0
        
        let leastTarget = HeartRateStabilityCalculator.getLeastTarget()
        
        let mostTarget = HeartRateStabilityCalculator.getMostTarget()
        
        let dangerZone = HeartRateStabilityCalculator.getDangerZone()
        
        if totalCount != -1 {
            
            for _ in 0...totalCount {
                
                if bpm[counter] <= Int(mostTarget) && bpm[counter] >= Int(leastTarget) {
                    globalVariable.stableHeartRate = globalVariable.stableHeartRate + 1
                    counter = counter + 1
                    
                }
                    
                else if bpm[counter] > 100 && bpm[counter] <= Int(leastTarget) || bpm[counter] >= Int(mostTarget) && bpm[counter] <= Int(dangerZone) {
                    globalVariable.outOfZone = globalVariable.outOfZone + 1
                    counter = counter + 1
                    
                }
                    
                else if bpm[counter] <= 100 {
                    globalVariable.numberOfRestingHeartRate = globalVariable.numberOfRestingHeartRate + 1
                    counter = counter + 1
                    
                }
                    
                else {
                    globalVariable.numberOfDanger = globalVariable.numberOfDanger + 1
                    counter = counter + 1
                    
                }
            }
        } else {
            globalVariable.noRecentWorkoutHeartRate = true
        }
        
        globalVariable.isFromCloud = true
        
        DispatchQueue.main.async {
            self.performSegue(withIdentifier: "savedResults", sender: self)
        }
    }
    
    private func editName(newName:String) {
        let predicate = NSPredicate(format: "TRUEPREDICATE")
        
        let query = CKQuery(recordType: "Workout", predicate: predicate)
        
        self.privateDatabase?.perform(query, inZoneWith: self.recordZone?.zoneID, completionHandler: ({results, error in
                                        
            if (error != nil) {
                DispatchQueue.main.async() {
                    print(error!)
                }
            } else {
                if results!.count > 0 {
                                                
                    let record = results![globalVariable.row]
                    self.currentRecord = record
                                                
                    if let record = self.currentRecord {
                                                    
                        DispatchQueue.main.async {
                            record.setObject(newName as CKRecordValue?, forKey: "title")
                        }
                        
                        self.privateDatabase?.save(record, completionHandler: ({returnRecord, error in
                            if error != nil {
                                    DispatchQueue.main.async() {
                                        print(error!)
                                    }
                            } else {
                                DispatchQueue.main.async {
                                    let alert = SCLAlertView()
                                    alert.addButton("Reload Now", action: {
                                        self.reloadTable()
                                    })
                                    alert.showSuccess("Renamed!", subTitle: "You have successfully renamed the record.", closeButtonTitle: "Later")
                                }
                            }
                        }))
                    }
                }
            }
        }))
    }
}

extension UIView {
    func shake() {
        self.transform = CGAffineTransform(translationX: 20, y: 0)
        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.2, initialSpringVelocity: 1, options: .curveEaseInOut, animations: {
            self.transform = CGAffineTransform.identity
        }, completion: nil)
    }
}
