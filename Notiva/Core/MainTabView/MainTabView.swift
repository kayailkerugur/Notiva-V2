//
//  MainTabView.swift
//  Notiva
//
//  Created by Ilker Ugur Kaya on 29.04.2026.
//

import SwiftUI

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: NotivaTab = .home
    
    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label(NotivaTab.home.title, systemImage: NotivaTab.home.icon)
            }
            .tag(NotivaTab.home)
            
            NavigationStack {
                FoldersView()
            }
            .tabItem {
                Label(NotivaTab.folders.title, systemImage: NotivaTab.folders.icon)
            }
            .tag(NotivaTab.folders)
            
            NavigationStack {
                NotesView()
            }
            .tabItem {
                Label(NotivaTab.notes.title, systemImage: NotivaTab.notes.icon)
            }
            .tag(NotivaTab.notes)
            
            NavigationStack {
                TasksView()
            }
            .tabItem {
                Label(NotivaTab.tasks.title, systemImage: NotivaTab.tasks.icon)
            }
            .tag(NotivaTab.tasks)
            
            NavigationStack {
                CalendarView()
            }
            .tabItem {
                Label(NotivaTab.calendar.title, systemImage: NotivaTab.calendar.icon)
            }
            .tag(NotivaTab.calendar)
        }
    }
}
