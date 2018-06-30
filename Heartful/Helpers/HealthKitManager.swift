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
                    
                    let input = workout.workoutActivityType.rawValue
                    
                    workoutNameDictionary.id2Type(input: input)
                    //print(HKWorkoutActivityType.archery.rawValue)
                    globalVariable.workoutCount = globalVariable.workoutCount + 1
                    //print(globalVariable.workoutCount)
                }
            }
        }
        
        healthStore.execute(query)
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
}
