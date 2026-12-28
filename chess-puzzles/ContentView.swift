import SwiftUI
import UserNotifications

class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Show the notification as a banner and play a sound even when app is in the foreground
        completionHandler([.banner, .sound])
    }
}

struct ContentView: View {
    @AppStorage("fontSize") var fontSize: Double = 16.0
    @AppStorage("loginStreak") var loginStreak: Int = 0
    @AppStorage("lastNotificationDate") var lastNotificationDate: String = ""
    @AppStorage("useAlternativeButtonColor") var useAlternativeButtonColor: Bool = false
    var currentButtonColor: Color {
        useAlternativeButtonColor ? Color("ButtonColor2") : Color("ButtonColor")
    }

    
    @State private var puzzleInfo: PuzzleInfo? = nil
    @State private var showPuzzleDetails = false
    @State private var errorMessage: String? = nil
    
    @State private var tacticsLeaders: [LeaderboardEntry] = []
    @State private var showTacticsLeaderboard = false
    
    // Animation state variables
    @State private var dailyPuzzleAnimate = false
    @State private var randomPuzzleAnimate = false
    @State private var tacticsAnimate = false
    
    private let puzzleHelper = PuzzleHelper()
    private let leaderboardHelper = LeaderboardHelper()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("Chess.com Daily Puzzles")
                    .font(.system(size: fontSize))
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .padding()
                
                // Daily Puzzle Button
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        dailyPuzzleAnimate = true
                    }
                    
                    Task {
                        do {
                            // Simulate login upon tapping Daily Puzzle
                            handleLoginEvent()
                            
                            let dailyPuzzleURL = "https://api.chess.com/pub/puzzle"
                            let fetchedPuzzle = try await puzzleHelper.fetchPuzzle(from: dailyPuzzleURL)
                            DispatchQueue.main.async {
                                self.puzzleInfo = fetchedPuzzle
                                self.errorMessage = nil
                                self.showPuzzleDetails = true
                            }
                        } catch {
                            DispatchQueue.main.async {
                                self.errorMessage = error.localizedDescription
                            }
                        }
                    }
                    
                    // Reset animation after delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            dailyPuzzleAnimate = false
                        }
                    }
                }) {
                    Text("Daily Puzzle")
                        .font(.system(size: fontSize))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(Color("TextColor"))
                        .background(currentButtonColor)
                        .cornerRadius(8)
                        .scaleEffect(dailyPuzzleAnimate ? 1.2 : 1.0)
                        .opacity(dailyPuzzleAnimate ? 0.0 : 1.0)
                }
                
                // Random Daily Puzzle Button
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.5, blendDuration: 0.3)) {
                        randomPuzzleAnimate = true
                    }
                    Task {
                        do {
                            let randomPuzzleURL = "https://api.chess.com/pub/puzzle/random"
                            let fetchedPuzzle = try await puzzleHelper.fetchPuzzle(from: randomPuzzleURL)
                            DispatchQueue.main.async {
                                self.puzzleInfo = fetchedPuzzle
                                self.errorMessage = nil
                                self.showPuzzleDetails = true
                            }
                        } catch {
                            DispatchQueue.main.async {
                                self.errorMessage = error.localizedDescription
                            }
                        }
                    }
                    // Reset the animation after a delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.5, blendDuration: 0.3)) {
                            randomPuzzleAnimate = false
                        }
                    }
                }) {
                    Text("Random Daily Puzzle")
                        .font(.system(size: fontSize))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(Color("TextColor"))
                        .background(currentButtonColor)
                        .cornerRadius(8)
                        .rotationEffect(.degrees(randomPuzzleAnimate ? 360 : 0))
                }
                
                // Tactics Leaderboard Button
                Button(action: {
                    tacticsAnimate = true
                    withAnimation(.easeInOut(duration: 0.3)) {}
                    Task {
                        do {
                            let leaderboards = try await leaderboardHelper.fetchLeaderboards()
                            DispatchQueue.main.async {
                                self.tacticsLeaders = leaderboards
                                self.errorMessage = nil
                                self.showTacticsLeaderboard = true
                            }
                        } catch {
                            DispatchQueue.main.async {
                                self.errorMessage = error.localizedDescription
                            }
                        }
                    }
                    
                    // Reset to original color after delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            tacticsAnimate = false
                        }
                    }
                }) {
                    Text("Tactics Leaderboard")
                        .font(.system(size: fontSize))
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(Color("TextColor"))
                        .background(tacticsAnimate ? Color.red : Color(currentButtonColor))
                        .cornerRadius(8)
                }
                
                VStack(spacing: 5) {
                    Text("Daily Chess Puzzle")
                        .font(.system(size: CGFloat(fontSize)))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal)

                    Spacer()
                    Text("Daily endpoint puzzle updated every 24 hours.")
                        .font(.system(size: CGFloat(fontSize)))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal)

                    Spacer()
                    Text("Random puzzle API refresh interval of 15 seconds.")
                        .font(.system(size: CGFloat(fontSize)))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal)
                }
                .padding(.horizontal)
                
                if let errorMessage = errorMessage {
                    Text("Error: \(errorMessage)")
                        .padding()
                }
                
                Spacer()
                
                Link(destination: URL(string: "https://www.chess.com")!) {
                    Text("chess.com")
                        .font(.system(size: fontSize))
                        .font(.footnote)
                        .fontWeight(.bold)
                }
                .padding(.bottom, 10)
                
                // Navigation for Puzzle Details
                NavigationLink(
                    destination: puzzleInfo.map { PuzzleDetailView(puzzleInfo: $0) },
                    isActive: $showPuzzleDetails
                ) {
                    EmptyView()
                }.hidden()
            }
            // Navigation for Tactics Leaderboard
            NavigationLink(
                destination: TacticsLeaderboardView(tacticsLeaders: tacticsLeaders),
                isActive: $showTacticsLeaderboard
            ) {
                EmptyView()
            }.hidden()
                .frame(maxWidth: .infinity, alignment: .center)
                .multilineTextAlignment(.center)
                .padding()
            
            VStack {
                Divider()
                HStack {
                    Spacer()
                    NavigationLink(destination: AppInfoView()) {
                        VStack {
                            Image(systemName: "info.circle")
                            Text("App Info")
                                .font(.system(size: fontSize))
                                .font(.caption)
                        }
                    }
                    Spacer()
                    NavigationLink(destination: SettingsView()) {
                        VStack {
                            Image(systemName: "gearshape")
                            Text("Settings")
                                .font(.system(size: fontSize))
                                .font(.caption)
                        }
                    }
                    Spacer()
                }
                .padding()
            }
            .frame(height: 80)
        }
        .ignoresSafeArea(edges: .bottom)
        .onAppear {
            // Set the notification delegate so notifications can appear while in foreground
            UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
            
            // Request notification permissions every time (for demonstration)
            // If you only want to request once, remove this and handle it elsewhere.
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
                if let error = error {
                    print("Notification permission error: \(error)")
                } else {
                    print("Notification permission granted: \(granted)")
                }
            }
        }
    }
    
    func handleLoginEvent() {
        // Increment login streak by 1
        loginStreak += 1
        
        if shouldSendNotification() {
            scheduleLoginNotification()
            updateLastNotificationDate()
        }
    }
    
    private func scheduleLoginNotification() {
        let content = UNMutableNotificationContent()
        content.title = "Good job!"
        content.body = "You’re on a \(loginStreak)-day login streak!"
        content.sound = .default
        
        let date = Date().addingTimeInterval(1)  // Trigger after 1 second for demo
        let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        let uuidString = UUID().uuidString
        let request = UNNotificationRequest(identifier: uuidString, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { (error) in
            if let error = error {
                print("Error showing notification: \(error)")
            } else {
                print("Notification scheduled successfully.")
            }
        }
    }
    
    private func shouldSendNotification() -> Bool {
        guard !lastNotificationDate.isEmpty else {
            return true // No record, send notification
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        if let lastDate = formatter.date(from: lastNotificationDate) {
            return Date().timeIntervalSince(lastDate) >= 24 * 60 * 60
        }
        return true
    }
    
    private func updateLastNotificationDate() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        lastNotificationDate = formatter.string(from: Date())
    }
}

#Preview {
    ContentView()
        .previewDevice("iPhone 15")
}

