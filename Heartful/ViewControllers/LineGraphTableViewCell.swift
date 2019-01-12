//
//  LineGraphTableViewCell.swift
//  Heartful
//
//  Created by Runkai Zhang on 7/10/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import ScrollableGraphView

class LineGraphTableViewCell: UITableViewCell, ScrollableGraphViewDataSource {

    func value(forPlot plot: Plot, atIndex pointIndex: Int) -> Double {
        // Return the data for each plot.
        switch(plot.identifier) {
        case "darkLine":
            
            if globalVariable.isFromCloud == true {
                let count = globalVariable.fetchedSavedWorkoutNames[globalVariable.row]["information"] as! [Double]
                
                return count[pointIndex]
            }
            else {
                let count = globalVariable.bpmDuringWorkout
                
                return Double(count[pointIndex])
            }
        default:
            return 0
        }
    }
    
    func label(atIndex pointIndex: Int) -> String {
        return "\(pointIndex)"
    }
    
    func numberOfPoints() -> Int {
        
        if globalVariable.isFromCloud == true {
        
            let numberOfPoints = globalVariable.fetchedSavedWorkoutNames[globalVariable.row]["information"]! as NSArray
            let points = numberOfPoints.count
            return points
        }
        else {
            let numberOfPoints = globalVariable.bpmDuringWorkout
            let points = numberOfPoints.count
            return points
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        let graphView = ScrollableGraphView(frame: CGRect(x: 0, y: 0, width: 375, height: 329.5), dataSource: self)
        
        // Setup the line plot.
        let linePlot = LinePlot(identifier: "darkLine")
        
        linePlot.lineWidth = 1
        linePlot.lineColor = UIColor.colorFromHex("#777777")
        linePlot.lineStyle = ScrollableGraphViewLineStyle.smooth
        
        linePlot.shouldFill = true
        linePlot.fillType = ScrollableGraphViewFillType.gradient
        linePlot.fillGradientType = ScrollableGraphViewGradientType.linear
        linePlot.fillGradientStartColor = UIColor.colorFromHex("#555555")
        linePlot.fillGradientEndColor = UIColor.colorFromHex("#444444")
        
        linePlot.adaptAnimationType = ScrollableGraphViewAnimationType.elastic
        
        let dotPlot = DotPlot(identifier: "darkLineDot") // Add dots as well.
        dotPlot.dataPointSize = 2
        dotPlot.dataPointFillColor = UIColor.white
        
        dotPlot.adaptAnimationType = ScrollableGraphViewAnimationType.elastic
        
        // Setup the reference lines.
        let referenceLines = ReferenceLines()
        
        referenceLines.referenceLineLabelFont = UIFont.boldSystemFont(ofSize: 8)
        referenceLines.referenceLineColor = UIColor.white.withAlphaComponent(0.2)
        referenceLines.referenceLineLabelColor = UIColor.white
        
        referenceLines.positionType = .absolute
        // Reference lines will be shown at these values on the y-axis.
        referenceLines.absolutePositions = [50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150, 160, 170, 180, 190, 200]
        referenceLines.includeMinMax = false
        
        referenceLines.dataPointLabelColor = UIColor.white.withAlphaComponent(0.5)
        
        // Setup the graph
        graphView.backgroundFillColor = UIColor.colorFromHex("#000000")
        graphView.dataPointSpacing = 80
        
        graphView.shouldAnimateOnStartup = true
        graphView.shouldAdaptRange = false
        graphView.shouldRangeAlwaysStartAtZero = true
        
        graphView.rangeMax = 200
        
        // Add everything to the graph.
        graphView.addReferenceLines(referenceLines: referenceLines)
        graphView.addPlot(plot: linePlot)
        graphView.addPlot(plot: dotPlot)
        
        if globalVariable.detailed == true {
            
            self.contentView.addSubview(graphView)
        }
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
