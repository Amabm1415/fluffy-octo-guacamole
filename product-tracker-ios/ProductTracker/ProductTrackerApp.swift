import SwiftUI

@main
struct ProductTrackerApp: App {
    @StateObject private var store = TrackerStore()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(store)
        }
    }
}
