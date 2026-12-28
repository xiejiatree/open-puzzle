//
//  Helpers.swift
//  chess-puzzles
//
//  Created by Erica Li on 12/5/24.
//

import Foundation

// Helper class to fetch puzzle data
class PuzzleHelper {
    func fetchPuzzle(from urlString: String) async throws -> PuzzleInfo {
        print("Fetching data from: \(urlString)")

        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        if let jsonString = String(data: data, encoding: .utf8) {
            print("Raw JSON Response: \(jsonString)")
        } else {
            print("No JSON data received.")
        }

        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            return try decoder.decode(PuzzleInfo.self, from: data)
        } catch {
            print("Error decoding data: \(error)")
            throw error
        }
    }
}

class LeaderboardHelper {
    func fetchLeaderboards() async throws -> [LeaderboardEntry] {
        let urlString = "https://api.chess.com/pub/leaderboards"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let tacticsData = try decoder.decode(LeaderboardsInfo.self, from: data)
        return tacticsData.tactics
    }
}
