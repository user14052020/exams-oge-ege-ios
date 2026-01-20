//
//  ReminderInterval.swift
//  ogeapp
//
//  Created by Vadim Maharram on 27.07.2020.
//  Copyright © 2020 Artur Zaytsev. All rights reserved.
//


import Foundation

struct ReminderInterval {
    let displayName : String
    let minutes : Int
    
    static let reminderIntervals: [ReminderInterval] = [
        ReminderInterval(displayName: "5 минут", minutes: 5),
        ReminderInterval(displayName: "10 минут", minutes: 10),
        ReminderInterval(displayName: "30 минут", minutes: 30),
        ReminderInterval(displayName: "Час", minutes: 60),
        ReminderInterval(displayName: "2 часа", minutes: 60 * 2),
        ReminderInterval(displayName: "3 часа", minutes: 60 * 3),
        ReminderInterval(displayName: "6 часов", minutes: 60 * 6),
        ReminderInterval(displayName: "День", minutes: 60 * 24),
        ReminderInterval(displayName: "2 дня", minutes: 60 * 24 * 2)
    ]
    
    static let defaultReminderIntervalIndex = 7
}
