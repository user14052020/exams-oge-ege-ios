//
//  DataStoreManager.swift
//  ogeapp
//
//  Created by Vadim Maharram on 27.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//

import Foundation

class DataStoreManager {
    
    private let ud : UserDefaults = UserDefaults.standard
    
    // MARK: Private Properties

    var numberOfTasksInOptionsHasBeenUpdated: Bool {
        get {
            guard let _ = ud.object(forKey: Key.numberOfTasksInOptionsHasBeenUpdated.rawValue) else { return false }
            return ud.bool(forKey: Key.numberOfTasksInOptionsHasBeenUpdated.rawValue)
        }
        set {
            ud.set(newValue, forKey: Key.numberOfTasksInOptionsHasBeenUpdated.rawValue)
        }
    }
    

    var wasPurchased: Bool {
        get {
            guard let _ = ud.object(forKey: Key.wasPurchased.rawValue) else { return false }
            return ud.bool(forKey: Key.wasPurchased.rawValue)
        }
        set {
            ud.set(newValue, forKey: Key.wasPurchased.rawValue)
        }
    }



    


    var currentVersion: Int {
        get {
            return ud.integer(forKey: Key.currentVersion.rawValue)
            
        }
        set {
            ud.set(newValue, forKey: Key.currentVersion.rawValue)
        }
    }
    

    // Keys for access to the storage
    private enum Key: String {

        case wasPurchased
        case numberOfTasksInOptionsHasBeenUpdated
        case currentVersion = "1"

    }
}
