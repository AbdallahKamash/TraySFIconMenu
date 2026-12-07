//
//  SFIconMenuApp.swift
//  SF Icon Menu
//
//  Created by Abdallah Kamash on 5/1/2026.
//


import SwiftUI

@main
struct SFIconMenuApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            SettingsView()
        }
    }
}
