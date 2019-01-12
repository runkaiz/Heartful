//
//  SharedCollectionViewController.swift
//  Heartful
//
//  Created by Runkai Zhang on 7/19/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import QRCodeReader
import AVFoundation
import SCLAlertView

class SharedCollectionViewController: UICollectionViewController, QRCodeReaderViewControllerDelegate {
    
    var record:[CKRecord] = []
    var string = [String.SubSequence]()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        if isKeyPresentInUserDefaults(key: "storedSharingData") == true {
            globalVariable.recievedData = UserDefaults.standard.array(forKey: "storedSharingData") as! [[String]]
        }
    }
  
    override func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }


    override func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isKeyPresentInUserDefaults(key: "storedSharingData") != true {
            return 0
        } else {
            return (UserDefaults.standard.array(forKey: "storedSharingData")?.count)!
        }
    }

    override func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as! SharedCollectionViewCell
    
        // Configure the cell
        cell.title.text = globalVariable.recievedData[indexPath.row][6]
        cell.name.text = globalVariable.recievedData[indexPath.row][5]
        globalVariable.row = indexPath.row
        
        return cell
    }
    
    override func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        globalVariable.row = indexPath.row
        performSegue(withIdentifier: "recievedLoading", sender: self)
    }
    
    lazy var reader: QRCodeReader = QRCodeReader()
    lazy var readerVC: QRCodeReaderViewController = {
        let builder = QRCodeReaderViewControllerBuilder {
            $0.reader                  = QRCodeReader(metadataObjectTypes: [.qr], captureDevicePosition: .back)
            $0.showTorchButton         = true
            $0.preferredStatusBarStyle = .lightContent
            
            $0.reader.stopScanningWhenCodeIsFound = false
        }
        
        return QRCodeReaderViewController(builder: builder)
    }()
    
    // MARK: - Actions
    
    private func checkScanPermissions() -> Bool {
        do {
            return try QRCodeReader.supportsMetadataObjectTypes()
        } catch let error as NSError {
            let alert: UIAlertController
            
            switch error.code {
            case -11852:
                alert = UIAlertController(title: "Error", message: "This app is not authorized to use Back Camera.", preferredStyle: .alert)
                
                alert.addAction(UIAlertAction(title: "Setting", style: .default, handler: { (_) in
                    DispatchQueue.main.async {
                        if URL(string: UIApplication.openSettingsURLString) != nil {
                            UIApplication.shared.open(URL(string:UIApplication.openSettingsURLString)!)
                        }
                    }
                }))
                
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            default:
                alert = UIAlertController(title: "Error", message: "Reader not supported by the current device", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
            }
            
            present(alert, animated: true, completion: nil)
            
            return false
        }
    }
    
    @IBAction func CameraClicked(_ sender: Any) {
        
        guard checkScanPermissions() else { return }
        
        readerVC.modalPresentationStyle = .formSheet
        readerVC.delegate               = self
        
        readerVC.completionBlock = { (result: QRCodeReaderResult?) in
            if let result = result {
                
                self.string = result.value.split(separator: "-")
                
                if self.string[0] == "heartful" {
                    
                    let alert = SCLAlertView()
                    alert.showSuccess("Successfully scanned!", subTitle: "Would you like to save this record?")
                    alert.addButton("Yep", action: {
                        self.fetchRecords()
                    })
                    alert.addButton("No", action: {})
                }
            }
        }
        
        present(readerVC, animated: true, completion: nil)
    }

    // MARK: - QRCodeReader Delegate Methods
    
    func reader(_ reader: QRCodeReaderViewController, didScanResult result: QRCodeReaderResult) {
        reader.stopScanning()
        
        dismiss(animated: true) { [weak self] in
            let index = result.value.index(result.value.startIndex, offsetBy: 8)
            let id = result.value[..<index]
            
            if id == "Heartful" {
                let data = result.value.components(separatedBy: "-")
                globalVariable.recievedData.append(data)
                if self!.isKeyPresentInUserDefaults(key: "storedSharingData") == false {
                    UserDefaults.standard.set(globalVariable.recievedData, forKey: "storedSharingData")
                } else {
                    var dataToSave = UserDefaults.standard.array(forKey: "storedSharingData") as! [[String]]
                    dataToSave.append(data)
                    UserDefaults.standard.set(dataToSave, forKey: "storedSharingData")
                }
                
                let alert = SCLAlertView()
                alert.showSuccess("Yes!", subTitle: "Successfully imported!")
                self!.collectionView.reloadData()
            } else {
                let alert = SCLAlertView()
                alert.showError("Oh oh", subTitle: "This is not a correct QR code!")
            }
        }
    }
    
    func isKeyPresentInUserDefaults(key: String) -> Bool {
        return UserDefaults.standard.object(forKey: key) != nil
    }
    
    func reader(_ reader: QRCodeReaderViewController, didSwitchCamera newCaptureDevice: AVCaptureDeviceInput) {
        print("Switching capturing to: \(newCaptureDevice.device.localizedName)")
    }
    func readerDidCancel(_ reader: QRCodeReaderViewController) {
        reader.stopScanning()
        
        dismiss(animated: true, completion: nil)
    }
    
    func fetchRecords() {
        // Fetch the record from the database
        
        SVProgressHUD.show()
        DispatchQueue.global(qos: .default).async(execute: {
            // time-consuming task
            
            globalVariable.fetchedSavedWorkoutNames = []
            globalVariable.fetchedSavedWorkoutIDs = []
            let predicate = NSPredicate(value: true)
            let query = CKQuery(recordType: "Friends", predicate: predicate)
            let operation = CKQueryOperation(query: query)
            
            var friendRecords: [CKRecord] = []
            
            operation.recordFetchedBlock = { record in
                friendRecords.append(record)
            }
            
            operation.queryCompletionBlock = { cursor, error in
            
                self.record = friendRecords
                
                DispatchQueue.main.async {
                    if self.detect() == false {
                        
                        self.saveNew()
                    }
                    
                }
            }
            
            CKContainer(identifier: "iCloud.org.numericdesign.Heartful-Runner").privateCloudDatabase.add(operation)
        })
    }
    
    func detect() -> Bool {
        
        if record[0]["name"] != nil {
            for i in record {
                
                let str = i["name"] as! String
                
                if str == self.string[6] {
                    return true
                }
            }
            
            return false
        }
        else {
            return false
        }
    }
    
    func saveNew() {
        
        let container = CKContainer(identifier: "iCloud.org.numericdesign.Heartful-Runner")
        let record = CKRecord(recordType: "Friends")
        record["name"] = self.string[6] as NSString
        record["numberOfDanger"] = Int(self.string[2])
        record["numberOfRestingHeartRate"] = Int(self.string[3])
        record["outOfZone"] = Int(self.string[4])
        record["stableHeartRate"] = Int(self.string[5])
        
        container.privateCloudDatabase.save(record) {[unowned self] _, error in
            DispatchQueue.main.async {
                
                if let error = error {
                    
                    _ = SCLAlertView().showError("CloudKit error", subTitle: error.localizedDescription)
                    
                    
                } else {
                    _ = SCLAlertView().showSuccess("Saved", subTitle: "Operation Successful")
                }
            }
        }
        
        SVProgressHUD.dismiss()
    }
    
}
