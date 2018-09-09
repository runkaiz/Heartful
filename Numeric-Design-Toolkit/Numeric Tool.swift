//
//  Numeric Tool.swift
//  Numeric-Design-Toolkit
//
//  Created by Runkai Zhang on 8/3/18.
//  Copyright © 2018 Numeric Design. All rights reserved.
//

import Foundation

open class tools {
    
    public static func roundButtonMagic(_ object:AnyObject) {
        
        object.layer?.cornerRadius = object.frame.size.width / 2
        object.layer?.masksToBounds = true
    }
}
