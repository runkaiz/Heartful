//
//  DashboardTableViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/18/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import ResearchKit
import AudioToolbox
import SCLAlertView

class DashboardTableViewController: UITableViewController {
    // MARK: Properties
    
    let impact = UINotificationFeedbackGenerator()
    
    @IBOutlet weak var pieChart: ORKPieChartView!
    
    var allCharts: [UIView] {
        return [pieChart]
    }
    
    let pieChartDataSource = PieChartDataSource()
    
    // MARK: UIViewController
    
    override func viewDidLoad() {
        super.viewDidLoad()
                
        // Set the data source for each graph
        pieChart.dataSource = pieChartDataSource
        // Set the table view to automatically calculate the height of cells.
        tableView.estimatedRowHeight = tableView.rowHeight
        tableView.rowHeight = UITableView.automaticDimension
        pieChart.animate(withDuration: 1.0)
        pieChart.lineWidth = 14
        pieChart.radiusScaleFactor = 0.5
        pieChart.title = "\(Int(HeartRateStabilityCalculator.getLeastTarget()))bpm ~ \(Int(HeartRateStabilityCalculator.getMostTarget()))bpm"
        pieChart.text = globalVariable.startDates[0]
        pieChart.noDataText = "You do not have any data"
        pieChart.drawsClockwise = true
        
        if globalVariable.noRecentWorkoutHeartRate == true {
            
            pieChart.showsPercentageLabels = false
        }
        
        tableView.backgroundColor = UIColor.black
        impact.prepare()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        impact.notificationOccurred(.success)
    }
    
}
