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
    
    @IBOutlet weak var hourSettings: UILabel!
    
    @IBOutlet weak var hourStepper: UIStepper!
    
    @IBOutlet weak var averageRate: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let healthManager = HealthKitManager()
        healthManager.requestAge()
        HealthKitManager.fetchRestingHeartRateData()
        
        hourStepper.wraps = true
        hourStepper.autorepeat = true
        hourStepper.maximumValue = 9
        hourStepper.minimumValue = 1
        //print(hourStepper.value)
        
        if HKHealthStore.isHealthDataAvailable() {
            HealthKitManager.requestPermissions()
            print("Yes, HealthKit is Available")
        } else {
            print("There is a problem accessing HealthKit")
        }
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(updateGraph(notification:)),
                                               name: NSNotification.Name(rawValue: "HeartRateDataAvailable"),
                                               object: nil)
        
    }
    
    @IBAction func CalcWorkoutPressed(_ sender: Any) {
        HeartRateStabilityCalculator.CalcWorkout()
    }
    
    @IBAction func CalcPressed(_ sender: Any) {
        HeartRateStabilityCalculator.CalcHeartRate()
        
        let delayInSeconds = 0.2
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + delayInSeconds) {
            if globalVariable.healtDataFetched == true {
                self.averageRate.text = "\(globalVariable.average)"
                globalVariable.healtDataFetched = false
            }
            else {
                DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + delayInSeconds) {
                    if globalVariable.healtDataFetched == true {
                        self.averageRate.text = "\(globalVariable.average)"
                        globalVariable.healtDataFetched = false
                    }
                }
            }
        }
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        
    }
    
    @objc func updateGraph(notification: Notification) {
        print(notification.object!)
    }
    
    @IBAction func stepperChanged(_ sender: Any) {
        hourSettings.text = "\(Int(hourStepper.value))"
        hourStepper.value = hourStepper.value * 60 * 60
        globalVariable.time = Int(hourStepper.value)
        
        print(globalVariable.time)
    }
}
