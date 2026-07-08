import SwiftUI

@main
struct RatatouilleSwiftUIApp: App {
    @StateObject private var pantryStore: PantryStore

    private let screenshotMode: ScreenshotMode

    init() {
        let mode = ScreenshotMode.current
        screenshotMode = mode
        _pantryStore = StateObject(wrappedValue: PantryStore(ingredients: mode.initialIngredients))
    }

    var body: some Scene {
        WindowGroup {
            RootView(mode: screenshotMode)
                .environmentObject(pantryStore)
        }
    }
}

private struct RootView: View {
    let mode: ScreenshotMode

    var body: some View {
        switch mode {
        case .home:
            HomeView()
        case .pantry:
            NavigationStack {
                PantryView()
            }
        case .results:
            NavigationStack {
                ResultsView()
            }
        }
    }
}

private enum ScreenshotMode {
    case home
    case pantry
    case results

    static var current: ScreenshotMode {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--screenshot-pantry") {
            return .pantry
        }
        if arguments.contains("--screenshot-results") {
            return .results
        }
        return .home
    }

    var initialIngredients: [String] {
        switch self {
        case .home:
            return []
        case .pantry, .results:
            return ["milk", "rice", "sugar", "ghee", "paneer", "cardamom"]
        }
    }
}
