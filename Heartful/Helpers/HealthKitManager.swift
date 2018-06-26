//
//  HealthKitManager.swift
//  Heartful Runner
//
//  Created by Runkai Zhang on 6/1/18.
//  Copyright © 2018 Runkai Zhang. All rights reserved.
//

import Foundation
import UIKit
import HealthKit

public class HealthKitManager {
    
    public static let healthStore = HKHealthStore()
    
    //Fetch data from few hours ago till now.
    
    public static func fetchWorkoutData() {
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

                    workoutNameDictionary.id2Type(input: workout.workoutActivityType.rawValue)
                    //print(HKWorkoutActivityType.archery.rawValue)
                    globalVariable.workoutCount = globalVariable.workoutCount + 1
                    //print(globalVariable.workoutCount)
                }
            }
        }
        
        healthStore.execute(query)
    }
    
    public static func fetchHeartWorkoutRateData(startDate: String, endDate: String) {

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
                globalVariable.workoutBPMStore.updateValue([Int(bpmDuringWorkout)], forKey: 1)
                //print(bpmDuringWorkout)
                if globalVariable.bpmDuringWorkout == [nil] {
                    globalVariable.noRecentWorkoutHeartRate = true
                }
            }
        }
        
        healthStore.execute(query);
        //print("Data successfully fetched")
    }
    
    public init () {
        
    }
    
    //Just like the title, request permissions.
    public static func requestPermissions() {
        let readDataTypes : Set = [HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.heartRate)!,
                                   HKWorkoutType.workoutType(), HKCharacteristicType.characteristicType(forIdentifier: HKCharacteristicTypeIdentifier.dateOfBirth)]
        
        healthStore.requestAuthorization(toShare: nil, read: readDataTypes as? Set<HKObjectType>, completion: { (success, error) in
            if success {
                //print("Authorization complete")
            } else {
                //print("Authorization error: \(String(describing: error?.localizedDescription))")
            }
        })
    }
    
    func requestAge() {
        //print("Requesting age")
        //1. This method throws an error if these data are not available.
        do{
            let birthdayComponents =  try HealthKitManager.healthStore.dateOfBirthComponents()
            //2. Use Calendar to calculate age.
            let today = Date()
            let calendar = Calendar.current
            let todayDateComponents = calendar.dateComponents([.year],
                                                              from: today)
            let thisYear = todayDateComponents.year!
            let age = thisYear - birthdayComponents.year!
            globalVariable.age = age
            
            //print("Age successfully requested")
        } catch {
            //print(error)
        }
    }
    
    public static func fetchRestingHeartRateData() {
        //print("Fetching resting heart rate data")
        
        let endDate = Date()
        
        let calendar = NSCalendar.current
        
        let startDate = calendar.date(byAdding: .day, value: 2, to: endDate)
        
        let predicate = HKSampleQuery.predicateForSamples(withStart: startDate, end: endDate)
        
        let restingHeartRate = HKObjectType.quantityType(forIdentifier: HKQuantityTypeIdentifier.restingHeartRate)!
        
        let query = HKStatisticsQuery.init(quantityType: restingHeartRate, quantitySamplePredicate: predicate, options: []) { (query, samples, error) in
            
            if let quantity = samples?.sumQuantity() {
                let unit = HKUnit.joule()
                globalVariable.restingHeartRate = quantity.doubleValue(for: unit)
                //print(globalVariable.restingHeartRate)
            }
            
        }
        
        healthStore.execute(query);
        //print("Data successfully fetched")
    }
}
