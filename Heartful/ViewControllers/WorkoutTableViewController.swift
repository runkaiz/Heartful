//
//  WorkoutTableViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/18/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import HealthKit

class WorkoutTableViewController: UITableViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let startDate = globalVariable.startDates[indexPath.row]
        let endDate = globalVariable.endDates[indexPath.row]
        
        fetchHeartWorkoutRateData(startDate: startDate, endDate: endDate, row: indexPath.row)
    }
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return globalVariable.workoutCount
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "workoutCell", for: indexPath) as! WorkoutTableViewCell

        // Configure the cell...
        
        cell.title.text = globalVariable.workoutName[indexPath.row]
        
        cell.subtitle.text = globalVariable.startDates[indexPath.row]
        
        return cell
    }
    
    /*
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    */
    
    func tableView(tableView: UITableView, canEditRowAtIndexPath indexPath: NSIndexPath) -> Bool {
        
        return true
    }
    
    func tableView(tableView: UITableView, commitEditingStyle editingStyle: UITableViewCell.EditingStyle, forRowAtIndexPath indexPath: NSIndexPath) {
       
    }
    
    override func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]? {
        
        let save = UITableViewRowAction(style: .normal, title: "Save") { action, index in
            //print("save button tapped")
        }
        
        save.backgroundColor = UIColor.green
        
        return [save]
    }
    
//    作者：芮星晨
//    链接：https://www.jianshu.com/p/87f269cfc598
//    來源：简书
//    简书著作权归作者所有，任何形式的转载都请联系作者获得授权并注明出处。
    
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72
    }
    
    // Override to support editing the table view.
//    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
//        if editingStyle == .delete {
//            // Delete the row from the data source
//            tableView.deleteRows(at: [indexPath], with: .fade)
//        } else if editingStyle == .insert {
//            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
//        }
//    }

    /*
    // Override to support rearranging the table view.
    override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {

    }
    */

    /*
    // Override to support conditional rearranging of the table view.
    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the item to be re-orderable.
        return true
    }
    */
    
    public func fetchHeartWorkoutRateData(startDate: String, endDate: String, row: Int) {
        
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
            self.fetchRestingHeartRateData(date: date!)
            
        }
        
        HealthKitManager.healthStore.execute(query)
        //print("Data successfully fetched")
    }
    
    public func calcTimesOfStable() {
        
        let totalCount = globalVariable.bpmDuringWorkout.count - 1
        
        let bpmDuringWorkout = globalVariable.bpmDuringWorkout
        
        var counter = 0
        
        let leastTarget = HeartRateStabilityCalculator.getLeastTarget()
        
        let mostTarget = HeartRateStabilityCalculator.getMostTarget()
        
        let dangerZone = HeartRateStabilityCalculator.getDangerZone()
        
        //print(totalCount)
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
        }
        
        self.performSegue(withIdentifier: "loading", sender: self)
    }
    
    public func fetchRestingHeartRateData(date: Date) {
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
            
            self.calcTimesOfStable()
            globalVariable.bpmDuringWorkout = []
            globalVariable.outOfZone = 0
            globalVariable.numberOfRestingHeartRate = 0
            globalVariable.stableHeartRate = 0
            globalVariable.numberOfDanger = 0
            
        }
        
        HealthKitManager.healthStore.execute(query);
        //print("Data successfully fetched")
    }
}
