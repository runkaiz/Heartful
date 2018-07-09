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
import HealthKit
import AAViewAnimator
import AudioToolbox

class SavedTableViewController: UITableViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.tableView.reloadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.tableView.reloadData()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.tableView.reloadData()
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
                        
                        let container = CKContainer(identifier: "iCloud.org.numericdesign.Heartful-Runner")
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
                        
                        CKContainer(identifier: "iCloud.org.numericdesign.Heartful-Runner").privateCloudDatabase.add(operation)
                        
                        DispatchQueue.main.async(execute: {
                            SVProgressHUD.dismiss()
                        })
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
        
        delete.backgroundColor = UIColor.red
        
        return [delete, edit]
    }
    
    @IBAction func reload(_ sender: Any) {
        
        SVProgressHUD.show()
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
                    
                    self.tableView.reloadData()
                    SVProgressHUD.dismiss()
                }
            }
            
            CKContainer(identifier: "iCloud.org.numericdesign.Heartful-Runner").privateCloudDatabase.add(operation)
        })
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        SVProgressHUD.show()
        DispatchQueue.global(qos: .default).async(execute: {
            // time-consuming task
            let bpmDuringWorkout = globalVariable.fetchedSavedWorkoutNames[indexPath.row]["information"]
            
            globalVariable.bpmDuringWorkout = []
            globalVariable.bpmDuringWorkout = bpmDuringWorkout as! [Int]
            
            let bpmCount = bpmDuringWorkout as! NSArray
            globalVariable.bpmDuringWorkoutShorten = []
            let numberOfShorten = Int(bpmCount.count / 15)
            var count = 0
            var counter = 0
            
            for i in count...14 {
                
                
                globalVariable.bpmDuringWorkoutShorten.append(bpmCount[indexPath.row] as! Double)
                
                counter = counter + numberOfShorten
                count = count + 1
            }
            self.fetchRestingHeartRateData(date: globalVariable.fetchedSavedWorkoutNames[indexPath.row]["date"]!, bpmDuringWorkout: bpmDuringWorkout)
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
            SVProgressHUD.dismiss()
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
        
        print(bpm[5])
        
        if totalCount != -1 {
            
            for i in 0...totalCount {
                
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
        
        DispatchQueue.main.async {
            self.performSegue(withIdentifier: "savedResults", sender: self)
        }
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
