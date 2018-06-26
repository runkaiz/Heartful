//
//  DashboardTableViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/18/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import ResearchKit

class DashboardTableViewController: UITableViewController {
    // MARK: Properties
    
    @IBOutlet weak var pieChart: ORKPieChartView!
    
    var allCharts: [UIView] {
        return [pieChart]
    }
    
    let pieChartDataSource = PieChartDataSource()
    
    // MARK: UIViewController
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        HealthKitManager.fetchRestingHeartRateData()
        
        // Set the data source for each graph
        pieChart.dataSource = pieChartDataSource
        // Set the table view to automatically calculate the height of cells.
        tableView.estimatedRowHeight = tableView.rowHeight
        tableView.rowHeight = UITableView.automaticDimension
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        // Animate any visible charts
        let visibleCells = tableView.visibleCells
        let visibleAnimatableCharts = visibleCells.compactMap { animatableChartInCell($0) }
        
        for chart in visibleAnimatableCharts {
            chart.animateWithDuration(0.5)
        }
    }
    
    // MARK: UITableViewDelegate
    
    override func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        // Animate charts as they're scrolled into view.
        if let animatableChart = animatableChartInCell(cell) {
            animatableChart.animateWithDuration(0.5)
        }
    }
    
    // MARK: Convenience
    
    func animatableChartInCell(_ cell: UITableViewCell) -> AnimatableChart? {
        for chart in allCharts {
            guard let animatableChart = chart as? AnimatableChart, chart.isDescendant(of: cell) else { continue }
            return animatableChart
        }
        
        return nil
    }

}
