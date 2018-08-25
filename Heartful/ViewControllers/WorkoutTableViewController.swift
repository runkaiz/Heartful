//
//  WorkoutTableViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/18/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import HealthKit
import SCLAlertView
import CloudKit
import AudioToolbox
import SVProgressHUD
import TableViewReloadAnimation

enum WorkoutKey: String {
    case title
    case date
    case information
}

extension CKRecord {
    
    subscript(key: WorkoutKey) -> Any? {
        get {
            return self[key.rawValue]
        }
        set {
            self[key.rawValue] = newValue as? CKRecordValue
        }
    }
    
}

class WorkoutTableViewController: UITableViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        globalVariable.workoutCount2Display = Int()
        globalVariable.startDate2Display = [String]()
        tableView.tableFooterView = UIView(frame: CGRect.zero)
        self.tableView.separatorColor = UIColor.clear
        self.tableView.reloadData()
    }
    
    @IBAction func saved(_ sender: Any) {
        
        fetchWorkouts()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        globalVariable.workoutCount2Display = globalVariable.workoutCount
        globalVariable.startDate2Display = globalVariable.startDates
        
        if globalVariable.isFirstTimeReload == true {
            tableView.reloadData(
            with: .simple(duration: 0.75, direction: .rotation3D(type: .ironMan),
                          constantDelay: 0))
            globalVariable.isFirstTimeReload = false
            let alert = SCLAlertView().showNotice("Notice", subTitle: "The app is going request permission to look you up by email, the only information we are using is your name. But if you are worried or uncleared about this feature, please go to this site: http://www.heartful.numericdesign.org/forum/t/2")
        }
        else {
            tableView.reloadData()
        }
    }
    
    override func tableView(_ tableView: UITableView, shouldHighlightRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let startDate = globalVariable.startDates[indexPath.row]
        let endDate = globalVariable.endDates[indexPath.row]
        
        SVProgressHUD.show()
        DispatchQueue.global(qos: .default).async(execute: {
            // time-consuming task
            self.fetchHeartWorkoutRateData(startDate: startDate, endDate: endDate, row: indexPath.row, simple: false)
            DispatchQueue.main.async(execute: {
                SVProgressHUD.dismiss()
            })
        })
    }
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return globalVariable.workoutCount2Display
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "workoutCell", for: indexPath) as! WorkoutTableViewCell

        // Configure the cell...
        
        cell.title.text = globalVariable.workoutName[indexPath.row]
        
        cell.subtitle.text = globalVariable.startDate2Display[indexPath.row]
        
        cell.icon.image = UIImage(named: globalVariable.workoutName[indexPath.row])
        
        return cell
    }
    
    func tableView(tableView: UITableView, canEditRowAtIndexPath indexPath: NSIndexPath) -> Bool {
        
        return true
    }
    
    func tableView(tableView: UITableView, commitEditingStyle editingStyle: UITableViewCell.EditingStyle, forRowAtIndexPath indexPath: NSIndexPath) {
       
    }
    
    override func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]? {
        
        let startDate = globalVariable.startDates[indexPath.row]
        let endDate = globalVariable.endDates[indexPath.row]
        
        
        let save = UITableViewRowAction(style: .normal, title: "Save") {action, index in
            
            CKContainer.default().accountStatus(completionHandler: { accountStatus, error in
                if accountStatus == .noAccount {
                    
                    let noiCloudAlert = SCLAlertView()
                    
                    noiCloudAlert.addButton("Take me to Settings", action: {
                        UIApplication.shared.open(URL(string:UIApplication.openSettingsURLString)!)
                    })
                    
                    noiCloudAlert.showInfo("Sign in to iCloud", subTitle: "Sign in to your iCloud account to write records. On the Home screen, launch Settings, tap iCloud, and enter your Apple ID. Turn iCloud Drive on. If you don't have an iCloud account, tap Create a new Apple ID.")
                    
                    
                } else {
                    // Insert your just-in-time schema code here
                    self.fetchHeartWorkoutRateDataToSave(startDate: startDate, endDate: endDate, row: indexPath.row)
                }
            })
        }
        
        save.backgroundColor = UIColor.green
        
        let share = UITableViewRowAction(style: .normal, title: "Share") {action, index in
            
            SVProgressHUD.show()
            DispatchQueue.global(qos: .default).async(execute: {
                // time-consuming task
                self.fetchHeartWorkoutRateData(startDate: startDate, endDate: endDate, row: indexPath.row, simple: true)
            })
        }
        
        share.backgroundColor = UIColor.gray
        
        return [save, share]
    }
    
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 150
    }
    
    func fetchHeartWorkoutRateData(startDate: String, endDate: String, row: Int, simple: Bool) {
        
        globalVariable.bpmDuringWorkout = []
        
        let formatter = DateFormatter()
        // initially set the format based on your datepicker date / server String
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        let beginning = formatter.date(from: startDate)
        
        let ending = formatter.date(from: endDate)
        
        let predicate = HKSampleQuery.predicateForSamples(withStart: beginning, end: ending)
        
        let heartRate = HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.heartRate)!
        
        let query = HKSampleQuery.init(sampleType: heartRate, predicate: predicate, limit: 0, sortDescriptors: []) { (query, samples, error) in
            guard let samples = samples as? [HKQuantitySample] else {
                fatalError("An error occured fetching data. In your app, try to handle this error gracefully. The error was: \(String(describing: error?.localizedDescription))");
            }
            for sample in samples {
                let bpmDuringWorkout = sample.quantity.doubleValue(for: HKUnit.heartRate())
                
                globalVariable.bpmDuringWorkout.append(Int(bpmDuringWorkout))
            }
            
            
            let date = formatter.date(from: globalVariable.endDates[row])
            self.fetchRestingHeartRateData(date: date!, simple: simple)
        }
        
        HealthKitManager.healthStore.execute(query)
        //print("Data successfully fetched")
    }
    
    func fetchHeartWorkoutRateDataToSave(startDate: String, endDate: String, row: Int) {
        
        let formatter = DateFormatter()
        // initially set the format based on your datepicker date / server String
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        let beginning = formatter.date(from: startDate)
        
        let ending = formatter.date(from: endDate)
        
        let predicate = HKSampleQuery.predicateForSamples(withStart: beginning, end: ending)
        
        let heartRate = HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.heartRate)!
        
        let query = HKSampleQuery.init(sampleType: heartRate, predicate: predicate, limit: 0, sortDescriptors: []) { (query, samples, error) in
            guard let samples = samples as? [HKQuantitySample] else {
                fatalError("An error occured fetching data. In your app, try to handle this error gracefully. The error was: \(String(describing: error?.localizedDescription))");
            }
            for sample in samples {
                let bpmDuringWorkout = sample.quantity.doubleValue(for: HKUnit.heartRate())
                
                globalVariable.workoutHeartRateToSave.append(Int(bpmDuringWorkout))
            }
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
            let date = dateFormatter.date(from: startDate)!
            
            let container = CKContainer(identifier: "iCloud.org.numericdesign.Heartful-Runner")
            let record = CKRecord(recordType: "Workout")
            record[.title] = globalVariable.workoutName[row]
            record[.date] = date
            record[.information] = globalVariable.workoutHeartRateToSave
            
            container.privateCloudDatabase.save(record) {[unowned self] _, error in
                DispatchQueue.main.async {
                    
                    if let error = error {
                        
                        _ = SCLAlertView().showError("CloudKit error", subTitle: error.localizedDescription)
                        
                        
                    } else {
                        _ = SCLAlertView().showSuccess("Saved", subTitle: "Operation Successful")
                    }
                }
            }
            
        }
        
        HealthKitManager.healthStore.execute(query)
        //print("Data successfully fetched")
    }
    
    
    private func calcTimesOfStable(simple: Bool) {
        
        let totalCount = globalVariable.bpmDuringWorkout.count - 1
        
        let bpmDuringWorkout = globalVariable.bpmDuringWorkout
        
        var counter = 0
        
        let leastTarget = HeartRateStabilityCalculator.getLeastTarget()
        
        let mostTarget = HeartRateStabilityCalculator.getMostTarget()
        
        let dangerZone = HeartRateStabilityCalculator.getDangerZone()
        
        if totalCount != -1 {
            
            for i in 0...totalCount {
                
                if bpmDuringWorkout[counter] <= Int(mostTarget) && bpmDuringWorkout[counter] >= Int(leastTarget) {
                    globalVariable.stableHeartRate = globalVariable.stableHeartRate + 1
                    counter = counter + 1
                    
                }
                    
                else if bpmDuringWorkout[counter] > 100 && bpmDuringWorkout[counter] <= Int(leastTarget) || bpmDuringWorkout[counter] >= Int(mostTarget) && bpmDuringWorkout[counter] <= Int(dangerZone) {
                    globalVariable.outOfZone = globalVariable.outOfZone + 1
                    counter = counter + 1
                    
                }
                    
                else if bpmDuringWorkout[counter] <= 100 {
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
        
        globalVariable.isFromCloud = false
        
        if simple == false {
            DispatchQueue.main.async {
                self.performSegue(withIdentifier: "loading", sender: self)
            }
        }
        else {
                
            DispatchQueue.main.async {
                CKContainer.default().requestApplicationPermission(.userDiscoverability) { (status, error) in
                    CKContainer.default().fetchUserRecordID { (record, error) in
                        CKContainer.default().discoverUserIdentity(withUserRecordID: record!, completionHandler:{ (userID, error) in
                                
                            globalVariable.userName = (userID?.nameComponents?.givenName)! + " " + (userID?.nameComponents?.familyName)!
                            
                            DispatchQueue.main.async {
                                self.performSegue(withIdentifier: "qr", sender: self)
                                DispatchQueue.main.async(execute: {
                                    SVProgressHUD.dismiss()
                                })
                            }
                        })
                    }
                }
            }
        }
    }
    
    private func fetchRestingHeartRateData(date: Date, simple: Bool) {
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
            
            self.calcTimesOfStable(simple: simple)
        }
        
        HealthKitManager.healthStore.execute(query);
        //print("Data successfully fetched")
    }
    
    private func fetchWorkouts() {
        // Fetch the record from the database
        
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
                    self.performSegue(withIdentifier: "saved", sender: self)
                    SVProgressHUD.dismiss()
                }
            }
            
            CKContainer(identifier: "iCloud.org.numericdesign.Heartful-Runner").privateCloudDatabase.add(operation)
        })
    }
}
