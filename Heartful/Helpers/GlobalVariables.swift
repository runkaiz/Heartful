//
//  GlobalVariables.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/9/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import Foundation

open class globalVariable {
    public static var time = Int()
    public static var startDates = Date()
    public static var endDates = Date()
    public static var bpmDuringWorkout = [Int]()
    public static var average = Int()
    public static var total = Int()
    public static var healtDataFetched = false
    public static var age = Int()
    public static var restingHeartRate = Double()
    public static var numberOfRestingHeartRate = Int()
    public static var outOfZone = Int()
    public static var stableHeartRate = Int()
    public static var noRecentWorkoutHeartRate = Bool()
}
