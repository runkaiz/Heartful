//
//  UnitConverter.swift
//  Heartful Runner
//
//  Created by Runkai Zhang on 6/6/18.
//  Copyright © 2018 Runkai Zhang. All rights reserved.
//

import HealthKit

extension HKUnit {
    
    public static func heartRate() -> HKUnit {
        return HKUnit.count().unitDivided(by: HKUnit.minute())
    }
    
    public static func targetZoneCalc() -> Int {
        return 10
    }
}
