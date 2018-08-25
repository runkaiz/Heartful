//
//  QRViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 7/23/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit

class QRViewController: UIViewController {

    @IBOutlet var QRCode: UIImageView!
    
    var qrcodeImage: CIImage!
    @IBOutlet var slider: UISlider!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        self.view.backgroundColor = getRandomColor()
        
        qrcodeImage = nil
        
        if globalVariable.noRecentWorkoutHeartRate == false {
            
            let seperator = "-"
            
            let numberOfRestingHeartRate = "\(globalVariable.numberOfRestingHeartRate)"
            let numberOfDanger = "\(globalVariable.numberOfDanger)"
            let outOfZone = "\(globalVariable.outOfZone)"
            let stableHeartRate = "\(globalVariable.stableHeartRate)"
            
            var name = String()
            
            if globalVariable.userName == "" {
                
                print(globalVariable.userName)
                name = "Unknown"
            } else {
                
                name = globalVariable.userName
            }
            
            var identity = String()
            
            if globalVariable.verionData == QRSharingIdentificationHistoryMenu.original.rawValue {
                
                identity = QRSharingIdentificationHistoryMenu.original.rawValue
            }
            
            var array = String()
            
            array = identity + seperator + numberOfRestingHeartRate + seperator + numberOfDanger + seperator + outOfZone + seperator + stableHeartRate + seperator + name
            
            let data = array.data(using: String.Encoding.isoLatin1, allowLossyConversion: false)
            
            print("-------------\(array)-------------")
            
            let filter = CIFilter(name: "CIQRCodeGenerator")
            
            filter?.setValue(data, forKey: "inputMessage")
            filter?.setValue("Q", forKey: "inputCorrectionLevel")
            
            self.qrcodeImage = filter?.outputImage
            self.displayQRCodeImage()
        }
        else {
            
            slider.isHidden = true
            QRCode.image = UIImage(named: "no data QR")
        }
    }
    
    func getRandomColor() -> UIColor{
        
        let randomRed:CGFloat = CGFloat(drand48())
        
        let randomGreen:CGFloat = CGFloat(drand48())
        
        let randomBlue:CGFloat = CGFloat(drand48())
        
        return UIColor(red: randomRed, green: randomGreen, blue: randomBlue, alpha: 1.0)
        
    }

    func displayQRCodeImage() {
        
        let scaleX = QRCode.frame.size.width / qrcodeImage.extent.size.width
        let scaleY = QRCode.frame.size.height / qrcodeImage.extent.size.height
        
        let transformedImage = qrcodeImage.transformed(by: CGAffineTransform(scaleX: scaleX, y: scaleY))
        
        QRCode.image = UIImage(ciImage: transformedImage)
        
    }
    
    @IBAction func changeImageViewScale(_ sender: Any) {
        
        QRCode.transform = CGAffineTransform(scaleX: CGFloat(slider.value), y: CGFloat(slider.value))
    }
}
