//
//  AppInfo.swift
//  chess-puzzles
//
//  Created by Erica Li on 12/5/24.
//

import SwiftUI

struct AppInfoView: View {
    private let appName = "Chess Puzzles"
    private let appVersion = "1.0" // Replace with actual version
    private let buildNumber = "1"  // Replace with actual build number
    private let copyright = "© 2024 Erica Li"
    private let developer = "Developer: Erica Li"
    private let apiDocumentationURL = "https://www.chess.com/news/view/published-data-api#pubapi-leaderboards"
    private let appIconCredits = "App icon by: @portableJim"
    private let freeImage = "https://www.freeimages.com/license"
    
    var body: some View {
        VStack(spacing: 20) {
            // App Icon Placeholder
            Image("Small_Icon") // Replace with the actual asset name for your app icon
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100) // Adjust size as needed
                .clipShape(RoundedRectangle(cornerRadius: 15))

            // App Name and Version Information
            Text(appName)
                .font(.title)
                .fontWeight(.bold)
            
            Text("Version \(appVersion) (\(buildNumber))")
                .font(.subheadline)
                .foregroundColor(.gray)

            // Copyright Information
            Text(copyright)
                .font(.footnote)
                .foregroundColor(.gray)

            // Developer Information
            Text("Developer: Erica Li")
                .font(.footnote)
            
            // API Documentation Link
            Link("Chess.com API Documentation", destination: URL(string: apiDocumentationURL)!)
                .font(.footnote)
                .foregroundColor(.blue)
            Link("Free Image App Icon Content License", destination: URL(string: freeImage)!)
                .font(.footnote)
                .foregroundColor(.blue)
            
            // App Icon Credits
            Text("App icon by: @portableJim")
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding()
        .navigationTitle("App Info")
    }
}

#Preview {
    AppInfoView()
        .previewDevice("iPhone 15")
}

