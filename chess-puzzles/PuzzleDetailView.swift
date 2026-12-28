//
//  PuzzleDetailView.swift
//  chess-puzzles
//
//  Created by Erica Li on 12/5/24.
//

import SwiftUI

struct PuzzleDetailView: View {
    let puzzleInfo: PuzzleInfo
    @AppStorage("fontSize") var fontSize: Double = 16.0
    @AppStorage("useAlternativeButtonColor") var useAlternativeButtonColor: Bool = false
    @AppStorage("hideSolutions") var hideSolutions: Bool = true
    
    var currentButtonColor: Color {
        useAlternativeButtonColor ? Color("ButtonColor2") : Color("ButtonColor")
    }

    @State private var showSolution = false
    @State private var showPGNOptions = false
    @State private var showFENOptions = false
    
    // State for share sheet
    @State private var shareItems: [Any] = []
    @State private var showShareSheet = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(puzzleInfo.title)
                    .font(.system(size: fontSize))
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Published on: \(formatDate(from: puzzleInfo.publishTime))")
                    .font(.system(size: fontSize))
                    .foregroundColor(.secondary)
                
                let color = parseFenForActiveColor(fen: puzzleInfo.fen)
                if color == "b" {
                    Text("Black to move")
                        .font(.system(size: fontSize))
                        .font(.headline)
                        .padding(.top, 10)
                } else if color == "w" {
                    Text("White to move")
                        .font(.system(size: fontSize))
                        .font(.headline)
                        .padding(.top, 10)
                } else {
                    Text("Unknown color")
                        .font(.system(size: fontSize))
                        .font(.headline)
                        .padding(.top, 10)
                }
                
                if let imageURL = URL(string: puzzleInfo.image) {
                    AsyncImage(url: imageURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                        case .failure:
                            Text("Failed to load image.")
                        case .empty:
                            ProgressView()
                        @unknown default:
                            EmptyView()
                        }
                    }
                }
                
                // Solution Section
                let solution = parseSolution(from: puzzleInfo.pgn)
                if hideSolutions {
                    // Show a button to reveal the solution
                    Button(action: {
                        showSolution.toggle()
                    }) {
                        Text(showSolution ? solution : String(localized: "Tap to reveal solution"))
                            .font(.system(size: fontSize))
                            .font(.headline)
                            .padding()
                            .foregroundColor(Color("TextColor"))
                            .background(currentButtonColor)
                            .cornerRadius(8)
                    }
                } else {
                    // Show the solution immediately
                    Text(solution)
                        .font(.system(size: fontSize))
                        .font(.headline)
                        .padding()
                        .foregroundColor(Color("TextColor"))
                        .background(currentButtonColor)
                        .cornerRadius(8)
                }
                
                // PGN Section with action button
                HStack {
                    Text("PGN (Raw):")
                        .font(.headline)
                    Spacer()
                    Button(action: {
                        showPGNOptions = true
                    }) {
                        Image(systemName: "doc.on.doc")
                    }
                }
                Text(puzzleInfo.pgn)
                    .font(.system(size: fontSize))
                    .foregroundColor(.secondary)
                    .padding(.bottom)
                
                // FEN Section with action button
                HStack {
                    Text("FEN:")
                        .font(.headline)
                    Spacer()
                    Button(action: {
                        showFENOptions = true
                    }) {
                        Image(systemName: "doc.on.doc")
                    }
                }
                Text(puzzleInfo.fen)
                    .font(.system(size: fontSize))
                    .foregroundColor(.secondary)
                    .padding(.bottom)
                
                Link("View Puzzle on Chess.com", destination: URL(string: puzzleInfo.url)!)
                    .font(.system(size: fontSize))
                    .foregroundColor(.blue)
            }
            .padding()
            // PGN Confirmation Dialog
            .confirmationDialog("PGN Options", isPresented: $showPGNOptions) {
                Button("Copy to Clipboard") {
                    copyToClipboard(puzzleInfo.pgn)
                }
                Button("Save") {
                    prepareAndShareFile(puzzleInfo.pgn, extension: "pgn")
                }
                Button("Cancel", role: .cancel) {}
            }
            // FEN Confirmation Dialog
            .confirmationDialog("FEN Options", isPresented: $showFENOptions) {
                Button("Copy to Clipboard") {
                    copyToClipboard(puzzleInfo.fen)
                }
                Button("Save") {
                    prepareAndShareFile(puzzleInfo.fen, extension: "fen")
                }
                Button("Cancel", role: .cancel) {}
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(activityItems: shareItems)
            }
        }
        .navigationTitle("Puzzle Details")
    }
    
    func copyToClipboard(_ text: String) {
        UIPasteboard.general.string = text
        print("Copied to clipboard: \(text)")
    }

    func prepareAndShareFile(_ content: String, extension ext: String) {
         let filename = "puzzle.\(ext)"
         let fileManager = FileManager.default
         do {
             let documentsURL = try fileManager.url(for: .documentDirectory,
                                                    in: .userDomainMask,
                                                    appropriateFor: nil,
                                                    create: false)
             let fileURL = documentsURL.appendingPathComponent(filename)
             try content.write(to: fileURL, atomically: true, encoding: .utf8)
             print("Saved to file: \(fileURL.path)")

             // Now present the share sheet
             shareItems = [fileURL]
             showShareSheet = true
         } catch {
             print("Error preparing file for share: \(error)")
         }
     }

    func saveToFile(_ content: String, extension ext: String) {
        let filename = "puzzle.\(ext)"
        let fileManager = FileManager.default
        do {
            let documentsURL = try fileManager.url(for: .documentDirectory,
                                                   in: .userDomainMask,
                                                   appropriateFor: nil,
                                                   create: false)
            let fileURL = documentsURL.appendingPathComponent(filename)
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            print("Saved to file: \(fileURL.path)")
        } catch {
            print("Error saving file: \(error)")
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    let applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems,
                                                  applicationActivities: applicationActivities)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// Helper to format Unix time to readable date
func formatDate(from timestamp: Int?) -> String {
    if let timestamp = timestamp {
        let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    } else {
        return "Unknown date"
    }
}

// Parse the FEN string to determine active color ('w' or 'b')
func parseFenForActiveColor(fen: String) -> String {
    let fields = fen.split(separator: " ")
    guard fields.count > 1 else {
        return ""
    }
    return String(fields[1])
}

// Parse the PGN to extract the solution moves
func parseSolution(from pgn: String) -> String {
    if let movesStartIndex = pgn.range(of: "1.")?.lowerBound {
        let moves = pgn[movesStartIndex...]
            .replacingOccurrences(of: "\r\n", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return moves
    }
    return "No solution available."
}

let mockPuzzle = PuzzleInfo(
    title: "Gotham's Birthday Bash",
    url: "https://www.chess.com/daily-chess-puzzle/2024-12-05",
    publishTime: 1733385600,
    fen: "4k2r/ppp2pb1/3p2p1/3Pp1B1/2P1P1n1/2N3q1/PP1QR1B1/R4K2 b k - 0 1",
    pgn: """
        [Event "Late-Titled-Tuesday-Blitz-March-12-2024"]
        [Site "Chess.com"]
        [Date "2024.03.12"]
        [White "Divljasvinja14"]
        [Black "GothamChess (Ra8 Removed)"]
        [Result "0-1"]
        [FEN "4k2r/ppp2pb1/3p2p1/3Pp1B1/2P1P1n1/2N3q1/PP1QR1B1/R4K2 b k - 0 1"]
        
        1... Nh2+ 2. Kg1 Nf3+ 3. Kf1 Rh1+ 4. Bxh1 Qg1# 0-1
        """,
    image: "https://www.chess.com/dynboard?fen=4k2r/ppp2pb1/3p2p1/3Pp1B1/2P1P1n1/2N3q1/PP1QR1B1/R4K2%20b%20k%20-%200%201&size=2"
)

#Preview {

    PuzzleDetailView(puzzleInfo: mockPuzzle)
        .previewDevice("iPhone 15")
}

