//
//  WorkoutNameDict.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/24/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import Foundation
import HealthKit

open class workoutNameDictionary {

    public static func id2Type(input: UInt) {
        
        if input == HKWorkoutActivityType.archery.rawValue {
            
            globalVariable.workoutName.append("Archery")
        }
        
        if input == HKWorkoutActivityType.americanFootball.rawValue {
            
            globalVariable.workoutName.append("American Football")
        }
        
        if input == HKWorkoutActivityType.walking.rawValue {
            
            globalVariable.workoutName.append("Walking")
        }
        
        if input == HKWorkoutActivityType.running.rawValue {
            
            globalVariable.workoutName.append("Running")
        }
        
        let archery = HKWorkoutActivityType.archery.rawValue
        let americanFootball = HKWorkoutActivityType.americanFootball.rawValue
        let walking = HKWorkoutActivityType.walking.rawValue
        let running = HKWorkoutActivityType.running.rawValue
        
        if input != archery && input != americanFootball && input != walking && input != running {
            
            globalVariable.workoutName.append("Not supported!")
        }
    }
    
}
