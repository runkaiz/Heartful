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
    
    public static func CalcWorkout() {
        
        HealthKitManager.fetchRestingHeartRateData()
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1) {
            
            let count = globalVariable.startDates.count - 1
            
            for i in 0...count {
                
                HealthKitManager.fetchHeartWorkoutRateData(startDate: globalVariable.startDates[i], endDate: globalVariable.endDates[i])
            }
        }
        
        HealthKitManager.fetchWorkoutData()
        
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 2) {
            calcTimesOfStable()
        }
    }
    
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
    
    public static func calcTimesOfStable() {
        
        let totalCount = globalVariable.bpmDuringWorkout.count - 1
        
        let bpmDuringWorkout = globalVariable.bpmDuringWorkout
        
        var counter = 0
        
        var numberOfStable = 0
        
        let leastTarget = getLeastTarget()
        
        let mostTarget = getMostTarget()
        
        while counter <= totalCount {
            
            if bpmDuringWorkout[counter] <= Int(mostTarget) && bpmDuringWorkout[counter] >= Int(leastTarget) {
                numberOfStable = numberOfStable + 1
                counter = counter + 1
                //print(counter)
            }
                
            else if bpmDuringWorkout[counter] > 100{
                globalVariable.outOfZone = globalVariable.outOfZone + 1
                counter = counter + 1
                //print(counter)
            }
            
            else {
                globalVariable.numberOfRestingHeartRate = globalVariable.numberOfRestingHeartRate + 1
                counter = counter + 1
                //print(counter)
            }
        }
        
        globalVariable.stableHeartRate = numberOfStable
        //print(numberOfStable)
        //print(globalVariable.outOfZone)
        //print(globalVariable.numberOfRestingHeartRate)
    }
}
