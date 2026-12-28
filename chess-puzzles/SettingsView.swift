//
//  SettingsView.swift
//  chess-puzzles
//
//  Created by Erica Li on 12/5/24.
//

import SwiftUI
import Combine

struct SettingsView: View {
    @AppStorage("isDarkMode") var isDarkMode: Bool = false
    @AppStorage("fontSize") var fontSize: Double = 16.0
    @AppStorage("useAlternativeButtonColor") var useAlternativeButtonColor: Bool = false
    @AppStorage("hideSolutions") var hideSolutions: Bool = true

    // Dynamically choose the button color based on the stored preference
    var currentButtonColor: Color {
        useAlternativeButtonColor ? Color("ButtonColor2") : Color("ButtonColor")
    }

    var body: some View {
        VStack(spacing: 20) {
            Text("Settings")
                .fontWeight(.bold)
                .font(.system(size: fontSize))

            Text("Adjust Font Size:")
                .font(.system(size: fontSize))

            Slider(value: $fontSize, in: 10...30, step: 1) {
                Text("Font Size")
            }
            .padding(.horizontal)

            Button(action: {
                // Toggle the dark mode state
                isDarkMode.toggle()
            }) {
                Text(isDarkMode ? "Light Mode" : "Dark Mode")
                    .font(.system(size: fontSize))
                    .foregroundColor(.white)
                    .padding()
                    .background(currentButtonColor)
                    .cornerRadius(10)
            }

            Button(action: {
                useAlternativeButtonColor.toggle()
            }) {
                Text("Toggle Button Palette")
                    .font(.system(size: fontSize))
                    .foregroundColor(.white)
                    .padding()
                    .background(currentButtonColor)
                    .cornerRadius(10)
            }
            
            Button(action: {
                hideSolutions.toggle()
            }) {
                Text(hideSolutions ? "Show Solutions by Default" : "Hide Solutions by Default")
                    .font(.system(size: fontSize))
                    .foregroundColor(.white)
                    .padding()
                    .background(currentButtonColor)
                    .cornerRadius(10)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Settings")
        .background(isDarkMode ? Color.black : Color(.systemBackground))
        .foregroundColor(isDarkMode ? .white : .black)
    }
}

#Preview {
    SettingsView()
        .previewDevice("iPhone 15")
}

