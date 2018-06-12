//
//  HeartRateStabilityCalculator.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/6/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import Foundation
import HealthKit

public class HeartRateStabilityCalculator {
    
    public static func CalcHeartRate() {
        HealthKitManager.fetchHeartRateData()
    }
    
    public static func CalcWorkout() {
        HealthKitManager.fetchWorkoutData()
        HealthKitManager.fetchHeartWorkoutRateData()
    }
    
    public static func getLeastTarget() -> Double {
        
        let MaximumRate = 220 - globalVariable.age
        
        return 220
    }
    
    public static func getMostTarget() -> Double {
        
        return 220
    }
}
