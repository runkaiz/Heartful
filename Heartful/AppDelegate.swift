//
//  AppDelegate.swift
//  Heartful
//
//  Created by Runkai Zhang on 6/6/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import UIKit
import Contentful

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?
    
    let client = Client(spaceId: "vspf1wkc0r1s", environmentId: "master", accessToken: "b062ef4c10239aa00d49019fd1524ab56eced6afba8a773379fe4cb95bb61b56")
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        let query = Query.where(contentTypeId: "blogPost")
        
        client.fetchArray(of: Entry.self, matching: query) { (result: Result<ArrayResponse<Entry>>) in
            switch result {
            case .success(let entriesArrayResponse):
                globalVariable.blogData = entriesArrayResponse.items
            case .error(let error):
                print("Oh no something went wrong: \(error)")
            }
        }
        
        return true
    }
}
