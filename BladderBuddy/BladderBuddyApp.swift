//
//  BladderBuddyApp.swift
//  BladderBuddy
//
//  Created by The Richards on 4/2/26.
//

import SwiftUI

@main
struct BladderBuddyApp: App {
    @StateObject private var reminderManager = ReminderManager.shared
    @StateObject private var sessionStore = SessionStore.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(reminderManager)
                .environmentObject(sessionStore)
                .task {
                    await reminderManager.requestAuthorization()
                    await reminderManager.checkAuthorization()
                }
        }
    }
}
