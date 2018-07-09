//
//  PieChartDataSource.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/18/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import ResearchKit

class PieChartDataSource: NSObject, ORKPieChartViewDataSource {
    // MARK: Types
    
    struct Segment {
        let title: String
        let value: Double
        let color: UIColor
    }
    
    // MARK: Properties
    
    let segments = [
        Segment(title: "Stable", value: Double(globalVariable.stableHeartRate), color: UIColor.green),
        Segment(title: "Unstable", value: Double(globalVariable.outOfZone), color: UIColor.orange),
        Segment(title: "Post Warm Up", value: Double(globalVariable.numberOfRestingHeartRate), color: UIColor.blue),
        Segment(title: "Danger", value: Double(globalVariable.numberOfDanger), color: UIColor.red)
    ]
    
    // MARK: ORKPieChartViewDataSource
    
    func numberOfSegments(in pieChartView: ORKPieChartView ) -> Int {
        
        return segments.count
    }
    
    func pieChartView(_ pieChartView: ORKPieChartView, valueForSegmentAt index: Int) -> CGFloat {
        return CGFloat(segments[index].value)
    }
    
    func pieChartView(_ pieChartView: ORKPieChartView, colorForSegmentAt index: Int) -> UIColor {
        return segments[index].color
    }
    
    func pieChartView(_ pieChartView: ORKPieChartView, titleForSegmentAt index: Int) -> String {
        return segments[index].title
    }
}

class LineGraphDataSource: NSObject, ORKValueRangeGraphChartViewDataSource {
    
    var plotPoints =
        [
            [
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[0])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[1])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[2])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[3])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[4])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[5])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[6])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[7])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[8])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[9])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[10])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[11])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[12])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[13])),
                ORKValueRange(value: Double(globalVariable.bpmDuringWorkoutShorten[14]))
                ]
    ]
    
    func numberOfPlots(in graphChartView: ORKGraphChartView) -> Int {
        return plotPoints.count
    }
    
    func graphChartView(_ graphChartView: ORKGraphChartView, dataPointForPointIndex pointIndex: Int, plotIndex: Int) -> ORKValueRange {
        return plotPoints[plotIndex][pointIndex]
    }
    
    func graphChartView(_ graphChartView: ORKGraphChartView, numberOfDataPointsForPlotIndex plotIndex: Int) -> Int {
        return 15
    }
    
    func maximumValue(for graphChartView: ORKGraphChartView) -> Double {
        return 200
    }
    
    func minimumValue(for graphChartView: ORKGraphChartView) -> Double {
        return Double(globalVariable.bpmDuringWorkout.min()!)
    }
    
    func graphChartView(_ graphChartView: ORKGraphChartView, titleForXAxisAtPointIndex pointIndex: Int) -> String? {
        return "\(pointIndex + 1)"
    }
    
    func graphChartView(_ graphChartView: ORKGraphChartView, drawsPointIndicatorsForPlotIndex plotIndex: Int) -> Bool {
        if plotIndex == 1 {
            return false
        }
        return true
    }
}
