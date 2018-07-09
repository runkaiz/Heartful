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
import SCLAlertView
import AudioToolbox

class ViewController: UIViewController {

    let healthStore = HKHealthStore()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        registerSettingsBundle()
        NotificationCenter.default.addObserver(self, selector: #selector(ViewController.defaultsChanged), name: UserDefaults.didChangeNotification, object: nil)
        defaultsChanged()
        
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
    
    func registerSettingsBundle() {
        let appDefaults = [String:AnyObject]()
        UserDefaults.standard.register(defaults: appDefaults)
    }
    
    @objc func defaultsChanged() {
        if UserDefaults.standard.bool(forKey: "detail_preference") {
            
            globalVariable.detailed = true
        }
        else {
            
            globalVariable.detailed = false
        }
    }
    
    @IBAction func calc(_ sender: Any) {
        fetchWorkoutData()
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if globalVariable.devAlertDismissed == false {
            let alertAppearance = SCLAlertView.SCLAppearance(
            
                showCloseButton: false
            )
            
            let alert = SCLAlertView(appearance: alertAppearance)
            
            alert.addButton("Dismiss") {
                
                globalVariable.devAlertDismissed = true
            }
            
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
            
            alert.showWarning("Alert!", subTitle: "This is an app in development, if you have any concern of its functionalities, please contact the developer.")
        }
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
                    
                    //print(input)
                    
                    workoutNameDictionary.id2Type(input: input)
                    //print(HKWorkoutActivityType.archery.rawValue)
                    globalVariable.workoutCount = globalVariable.workoutCount + 1
                    //print(globalVariable.workoutCount)
                }
            }
            
            DispatchQueue.main.async {
                self.performSegue(withIdentifier: "table", sender: self)
            }
        }
        
        healthStore.execute(query)
    }
}
