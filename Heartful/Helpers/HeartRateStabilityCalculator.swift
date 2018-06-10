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
}
