//
//  Notifications.swift
//  Heartful
//
//  Created by Runkai Zhang on 7/8/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import Foundation
import UserNotifications

public func createCustomSimplifiedNotifcation(title: String, subtitle: String, body: String, badge: NSNumber?) {
    //creating the notification content
    let content = UNMutableNotificationContent()
    
    //adding title, subtitle, body and badge
    content.title = title
    content.subtitle = subtitle
    content.body = body
    content.badge = badge
    
    //getting the notification trigger
    //it will be called after 5 seconds
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
    
    //getting the notification request
    let request = UNNotificationRequest(identifier: "SimplifiedIOSNotification", content: content, trigger: trigger)
    
    //adding the notification to notification center
    UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
}
