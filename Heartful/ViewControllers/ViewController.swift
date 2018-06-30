//
//  ViewController.swift
//  Heartful Runner
//
//  Created by Runkai Zhang on 6/1/18.
//  Copyright © 2018 Runkai Zhang. All rights reserved.
//

import UIKit
import HealthKit
import ResearchKit

class ViewController: UIViewController {

    let healthStore = HKHealthStore()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        //print(hourStepper.value)
        
        if HKHealthStore.isHealthDataAvailable() {
            HealthKitManager.requestPermissions()
            //print("Yes, HealthKit is Available")
        } else {
            //print("There is a problem accessing HealthKit")
        }
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(updateGraph(notification:)),
                                               name: NSNotification.Name(rawValue: "HeartRateDataAvailable"),
                                               object: nil)
        
        
        HealthKitManager().requestAge()
        
    }
    
    @IBAction func calc(_ sender: Any) {
        fetchWorkoutData()
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        
    }
    
    @objc func updateGraph(notification: Notification) {
        print(notification.object!)
    }
    
    public func fetchWorkoutData() {
        let endDate = Date()
        let predicate = HKQuery.predicateForSamples(withStart: Date.distantPast, end: endDate)
        let workout = HKWorkoutType.workoutType()
        let sortDescripter = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
        let query = HKSampleQuery(sampleType: workout, predicate: predicate, limit: 99, sortDescriptors: [sortDescripter]) { (HKSampleQuery, samples, theError) in
            //print("Yeah!")
            for sample in samples! {
                if let workout = sample as? HKWorkout {
                    //print(workout.duration)
                    
                    let formatter = DateFormatter()
                    // initially set the format based on your datepicker date / server String
                    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                    
                    let startDate = formatter.string(from: workout.startDate)
                    let endDate = formatter.string(from: workout.endDate)
                    
                    globalVariable.endDates.append(endDate)
                    globalVariable.startDates.append(startDate)
                    
                    let input = workout.workoutActivityType.rawValue
                    
                    workoutNameDictionary.id2Type(input: input)
                    //print(HKWorkoutActivityType.archery.rawValue)
                    globalVariable.workoutCount = globalVariable.workoutCount + 1
                    //print(globalVariable.workoutCount)
                }
            }
            
            self.performSegue(withIdentifier: "table", sender: self)
        }
        
        healthStore.execute(query)
    }
}
