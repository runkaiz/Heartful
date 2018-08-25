//
//  GlobalVariables.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/9/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import Foundation
import CloudKit

open class globalVariable {
    
    public static var time = Int()
    public static var startDates = [String]()
    public static var endDates = [String]()
    public static var bpmDuringWorkout = [Int]()
    public static var average = Int()
    public static var total = Int()
    public static var age = Int()
    public static var restingHeartRate = Double()
    public static var numberOfRestingHeartRate = Int()
    public static var outOfZone = Int()
    public static var stableHeartRate = Int()
    public static var numberOfDanger = Int()
    public static var noRecentWorkoutHeartRate = Bool()
    public static var workoutCount = Int()
    public static var workoutName = [String]()
    public static var workoutHeartRateToSave = [Int]()
    public static var fetchedSavedWorkoutNames: [CKRecord] = []
    public static var fetchedSavedWorkoutIDs = [CKRecord.ID]()
    public static var row = Int()
    public static var detailed = Bool()
    public static var startDate2Display = [String]()
    public static var workoutCount2Display = Int()
    public static var devAlertDismissed = false
    public static var friends = [Int: String]()
    public static var isFromCloud = Bool()
    public static var isFirstTimeReload = true
    public static var userName = String()
    public static var verionData = String()
}
