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

    override func viewDidLoad() {
        super.viewDidLoad()
        
        HealthKitManager().requestAge()
        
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
        
    }
    
    @IBAction func CalcWorkoutPressed(_ sender: Any) {
        
    }
    
    @IBAction func calc(_ sender: Any) {
        HeartRateStabilityCalculator.CalcWorkout()
        
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        
    }
    
    @objc func updateGraph(notification: Notification) {
        print(notification.object!)
    }
}
