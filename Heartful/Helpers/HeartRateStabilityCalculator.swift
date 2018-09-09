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
    
    public static func getLeastTarget() -> Double {
        
        let MaximumRate = 220 - globalVariable.age
        
        let HRR = MaximumRate - Int(globalVariable.restingHeartRate)
        
        let leastTarget = Double(HRR) * 0.7 + globalVariable.restingHeartRate
        
        return leastTarget
    }
    
    public static func getMostTarget() -> Double {
        
        let MaximumRate = 220 - globalVariable.age
        
        let HRR = MaximumRate - Int(globalVariable.restingHeartRate)
        
        let mostTarget = Double(HRR) * 0.85 + globalVariable.restingHeartRate
        
        return mostTarget
    }
    
    public static func getDangerZone() -> Double {
        
        let MaximumRate = 220 - globalVariable.age
        
        return Double(MaximumRate)
    }
}
