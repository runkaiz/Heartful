//
//  DashboardTableViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/18/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import AudioToolbox
import SCLAlertView
import ScrollableGraphView
import ResearchKit

class DashboardTableViewController: UITableViewController {
    
    // MARK: Properties
    
    let impact = UINotificationFeedbackGenerator()
    
    @IBOutlet weak var lineCell: UITableViewCell!
    
    @IBOutlet weak var pieChart: ORKPieChartView!
    
    var allCharts: [UIView] {
        return [pieChart]
    }
    
    let pieChartDataSource = PieChartDataSource()
    
    // MARK: UIViewController
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if globalVariable.detailed == true {
            
        }
        else {
            
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Set the data source for each graph
        pieChart.dataSource = pieChartDataSource
        
        self.tableView.separatorStyle = .none
        
        // Set the table view to automatically calculate the height of cells.
        tableView.estimatedRowHeight = tableView.rowHeight
        tableView.rowHeight = UITableView.automaticDimension
        pieChart.animate(withDuration: 1.0)
        pieChart.lineWidth = 25
        pieChart.radiusScaleFactor = 0.5
        pieChart.title = "\(Int(HeartRateStabilityCalculator.getLeastTarget()))bpm ~ \(Int(HeartRateStabilityCalculator.getMostTarget()))bpm"
        pieChart.text = globalVariable.startDates[globalVariable.row]
        pieChart.noDataText = "You do not have any data"
        pieChart.drawsClockwise = true
        
        if globalVariable.noRecentWorkoutHeartRate == true {
            
            pieChart.showsPercentageLabels = false
        }
        
        impact.prepare()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        impact.notificationOccurred(.success)
    }
    
}
