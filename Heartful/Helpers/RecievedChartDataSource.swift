//
//  PieChartDataSource.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/18/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import ScrollableGraphView
import ResearchKit

class RecievedPieChartDataSource: NSObject, ORKPieChartViewDataSource {
    // MARK: Types
    
    struct Segment {
        let title: String
        let value: Double
        let color: UIColor
    }
    
    // MARK: Properties
    
    let segments = [
        Segment(title: "Stable", value: Double(globalVariable.recievedData[globalVariable.row][4])!, color: UIColor.green),
        Segment(title: "Unstable", value: Double(globalVariable.recievedData[globalVariable.row][3])!, color: UIColor.orange),
        Segment(title: "Post Warm Up", value: Double(globalVariable.recievedData[globalVariable.row][1])!, color: UIColor.blue),
        Segment(title: "Danger", value: Double(globalVariable.recievedData[globalVariable.row][2])!, color: UIColor.red)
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
