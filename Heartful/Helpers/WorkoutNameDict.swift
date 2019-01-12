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
        
        if input == HKWorkoutActivityType.gymnastics.rawValue {
            
            globalVariable.workoutName.append("Gymnastics")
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
        
        if input == HKWorkoutActivityType.tennis.rawValue {
            
            globalVariable.workoutName.append("Tennis")
        }
        
        if input == HKWorkoutActivityType.swimming.rawValue {
            
            globalVariable.workoutName.append("Swimming")
        }
        
        if input == HKWorkoutActivityType.wheelchairRunPace.rawValue {
            
            globalVariable.workoutName.append("Wheelchair Running")
        }
        
        if input == HKWorkoutActivityType.wheelchairWalkPace.rawValue {
            
            globalVariable.workoutName.append("Wheelchair Walking")
        }
        
        if input == HKWorkoutActivityType.basketball.rawValue {
            
            globalVariable.workoutName.append("Basketball")
        }
        
        if input == HKWorkoutActivityType.other.rawValue {
            
            globalVariable.workoutName.append("Other")
        }
        
        if input == HKWorkoutActivityType.hiking.rawValue {
            
            globalVariable.workoutName.append("Hiking")
        }
        
        if input == HKWorkoutActivityType.cycling.rawValue {
            
            globalVariable.workoutName.append("Cycling")
        }
        
        if input == HKWorkoutActivityType.elliptical.rawValue {
            
            globalVariable.workoutName.append("Elliptical")
        }
        
        if input == HKWorkoutActivityType.highIntensityIntervalTraining.rawValue {
            
            globalVariable.workoutName.append("High Intensity Interval Training")
        }
        
        if input == HKWorkoutActivityType.soccer.rawValue {
            
            globalVariable.workoutName.append("Soccer")
        }
    }
}
