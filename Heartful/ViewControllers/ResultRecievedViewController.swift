//
//  ResultRecievedViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 1/11/19.
//  Copyright © 2019 Runkai Zhang. All rights reserved.
//

import UIKit
import ResearchKit
import AudioToolbox

class ResultRecievedViewController: UIViewController {

    @IBOutlet var pieChart: ORKPieChartView!
    
    let impact = UINotificationFeedbackGenerator()
    
    var allCharts: [UIView] {
        return [pieChart]
    }
    
    let pieChartDataSource = RecievedPieChartDataSource()
    
    override func viewDidLoad() {
        super.viewDidLoad()
         
        pieChart.dataSource = pieChartDataSource
        
        pieChart.animate(withDuration: 1.0)
        pieChart.lineWidth = 25
        pieChart.radiusScaleFactor = 0.5
        pieChart.title = globalVariable.recievedData[globalVariable.row][6]
        pieChart.text = "Record from \(globalVariable.recievedData[globalVariable.row][5])"
        pieChart.noDataText = "You do not have any data"
        pieChart.drawsClockwise = true
        
        impact.prepare()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        impact.notificationOccurred(.success)
    }
}
