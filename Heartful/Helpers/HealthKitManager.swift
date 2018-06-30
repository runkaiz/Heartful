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
