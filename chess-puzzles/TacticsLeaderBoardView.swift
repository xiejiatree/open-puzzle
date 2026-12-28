//
//  TacticsLeaderBoardView.swift
//  chess-puzzles
//
//  Created by Erica Li on 12/5/24.
//

import SwiftUI

struct TacticsLeaderboardView: View {
    @AppStorage("useAlternativeButtonColor") var useAlternativeButtonColor: Bool = false

    @AppStorage("fontSize") var fontSize: Double = 16.0

    let tacticsLeaders: [LeaderboardEntry]

    var body: some View {
        List(tacticsLeaders, id: \.username) { entry in
            VStack(alignment: .leading) {
                Text("\(entry.rank). \(entry.username)")
  
                    .font(.system(size: fontSize))
                    .font(.headline)
                Text("Score: \(entry.score)")

                    .font(.system(size: fontSize))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("Tactics Leaderboard")
    }
}
