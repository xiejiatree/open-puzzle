//
//  Models.swift
//  chess-puzzles
//
//  Created by Erica Li on 12/5/24.
//

import Foundation

struct PuzzleInfo: Codable {
    let title: String
    let url: String
    let publishTime: Int?
    let fen: String
    let pgn: String
    let image: String
}

struct LeaderboardEntry: Codable {
    let playerId: Int?
    let id: String?
    let url: String
    let username: String
    let score: Int
    let rank: Int

    enum CodingKeys: String, CodingKey {
        case playerId = "player_id"
        case id = "@id"
        case url, username, score, rank
    }
}

struct LeaderboardsInfo: Codable {
    let tactics: [LeaderboardEntry]
}

