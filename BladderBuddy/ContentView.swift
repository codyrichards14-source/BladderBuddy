//
//  ContentView.swift
//  BladderBuddy
//
//  Created by The Richards on 4/2/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            ScheduleView()
                .tabItem {
                    Label("Schedule", systemImage: "clock.fill")
                }

            HistoryView()
                .tabItem {
                    Label("History", systemImage: "list.bullet.clipboard.fill")
                }
        }
        .tint(.teal)
    }
}

#Preview {
    ContentView()
        .environmentObject(ReminderManager.shared)
        .environmentObject(SessionStore.shared)
}
