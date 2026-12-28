//
//  chess_puzzlesApp.swift
//  chess-puzzles
//
//  Created by Erica Li on 12/5/24.
//

import SwiftUI

@main
struct chess_puzzlesApp: App {
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    @AppStorage("fontSize") var fontSize: Double = 16.0
    @AppStorage("loginStreak") var loginStreak: Int = 0
    @AppStorage("lastNotificationDate") var lastNotificationDate: String = ""
    @AppStorage("useAlternativeButtonColor") var useAlternativeButtonColor: Bool = false


    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
}
