import SwiftUI
import Clarity

@main struct TuCuatroChordsApp: App {
    init() {
        Self.startClarityIfNeeded()
    }

    var body: some Scene {
        WindowGroup {
            ChordsSplashGate()
        }
    }

    /// Starts Microsoft Clarity on the main thread for normal launches.
    /// Unit and UI tests skip initialization so test runs do not upload sessions.
    /// Release builds keep the SDK default log level (none). No consent API is called.
    private static func startClarityIfNeeded() {
        guard !isRunningTests else { return }

        let config = ClarityConfig(projectId: "100yc61e0u1")
        _ = ClaritySDK.initialize(config: config)
    }

    private static var isRunningTests: Bool {
        let environment = ProcessInfo.processInfo.environment
        if environment["XCTestConfigurationFilePath"] != nil { return true }
        if environment["XCTestBundlePath"] != nil { return true }
        if environment["XCTestSessionIdentifier"] != nil { return true }
        return NSClassFromString("XCTestCase") != nil
    }
}


private struct ChordsSplashGate: View {
    @State private var showSplash = true

    var body: some View {
        ZStack {
            ContentView()

            if showSplash {
                Color(red: 0.071, green: 0.063, blue: 0.051)
                    .ignoresSafeArea()

                Image("TuCuatroMark")
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 420_000_000)
            withAnimation(.easeOut(duration: 0.16)) {
                showSplash = false
            }
        }
    }
}
