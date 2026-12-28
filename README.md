# Chess Puzzles

An iOS app, written in SwiftUI, for browsing [Chess.com](https://www.chess.com) daily puzzles. View today's puzzle or a random one from the archive, reveal the solution, and export the position to a chess engine.

It uses Chess.com's public, read-only [Published Data API](https://www.chess.com/news/view/published-data-api), so no account or API key is needed. There are no third-party dependencies.

## Features

- **Daily and random puzzles:** title, publication date, board image, side to move, solution, and raw PGN and FEN.
- **Hidden solutions:** tap to reveal, or show them by default in Settings.
- **PGN and FEN export:** copy to the clipboard, or save a `.pgn` or `.fen` file and open the iOS share sheet.
- **Tactics leaderboard:** top players' ranks, usernames and scores.
- **Settings:** font size (10–30 pt), light or dark mode, button palette, and solution visibility. All are saved between launches.
- **Notifications:** a local notification with a visit count when you open the daily puzzle, at most once every 24 hours.
- **Localization:** English and Traditional Chinese.

## Getting started

Requires Xcode 15.2 or later and an iOS 17.2 or later simulator or device.

```sh
git clone https://github.com/xiejiatree/open-puzzle.git
cd open-puzzle
open chess-puzzles.xcodeproj
```

The checked-in project file only references `ContentView.swift` and `chess_puzzlesApp.swift`, so **it won't build until you add the remaining files**:

1. Choose **File → Add Files to "chess-puzzles"…**
2. Select `Localizable.xcstrings` and the other `.swift` files in `chess-puzzles/`, and add them to the `chess-puzzles` target.
3. For the Chinese translation, add **Chinese, Traditional** under the project's **Info → Localizations**.
4. Pick an iPhone simulator and run.

To run on a physical device, also set your own team under **Signing & Capabilities**.

## Implementation

### Structure

| File | Responsibility |
| --- | --- |
| `chess_puzzlesApp.swift` | App entry point; applies the light or dark color scheme |
| `ContentView.swift` | Home screen, navigation, request handling, button animations, notifications |
| `PuzzleDetailView.swift` | Puzzle screen, PGN and FEN parsing, export, share sheet wrapper |
| `TacticsLeaderBoardView.swift` | Leaderboard list |
| `SettingsView.swift` | User preferences |
| `AppInfo.swift` | Version, credits and links |
| `Helpers.swift` | `PuzzleHelper` and `LeaderboardHelper`, the networking code |
| `Models.swift` | `Codable` types for the API responses |
| `UserNotifications.swift` | An `AppDelegate` for notifications; not currently connected to the app |
| `Localizable.xcstrings` | String catalog |

### Data flow

1. Tapping a home screen button starts a `Task` that calls one of the helper classes.
2. The helper makes the request with `URLSession` and `async`/`await`, and throws unless the status is 200.
3. `JSONDecoder` turns the response into a `PuzzleInfo` or a list of `LeaderboardEntry` values.
4. `ContentView` stores the result in `@State` and navigates to the matching screen. If anything throws, it shows the error on the home screen instead.

| Endpoint (`https://api.chess.com/pub`) | Used for |
| --- | --- |
| `/puzzle` | Today's puzzle |
| `/puzzle/random` | A random past puzzle |
| `/leaderboards` | The `tactics` leaderboard |

Board images are loaded from the URL in the puzzle response using `AsyncImage`.

### Reading the puzzle

- **Side to move** is the second space-separated field of the FEN: `w` or `b`.
- **The solution** is the PGN text from the first `1.` onward, which skips the header tags.

### Export

Saving writes `puzzle.pgn` or `puzzle.fen` to the app's Documents directory, replacing any earlier export. The file is then passed to `UIActivityViewController`, wrapped for SwiftUI with `UIViewControllerRepresentable`.

### Persistence

Preferences and notification state are stored in `UserDefaults` through `@AppStorage`, so changes apply across screens immediately. Puzzles are not saved for offline use.

### Notifications

The app asks for permission when the home screen appears. Opening the daily puzzle increments a counter and, if 24 hours have passed since the last notification, schedules one for a second later. A `UNUserNotificationCenterDelegate` lets the banner appear while the app is open.

## Known limitations

- The "login streak" counts taps on **Daily Puzzle**, not consecutive days.
- Solution parsing can include header text when a tag contains `1.`, such as the date `2024.01.12`.
- The board is a static image, so moves can't be played in the app.
- There are no automated tests.

## Credits

- Puzzle and leaderboard data: [Chess.com](https://www.chess.com). This project is not affiliated with Chess.com.
- Knight icon: @portableJim, via [FreeImages](https://www.freeimages.com/license).

Created by Erica Li.
