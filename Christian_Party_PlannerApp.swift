import SwiftUI

@main
struct FaithfulGatheringsApp: App {
    @StateObject private var store = EventStore()

    var body: some Scene {
        WindowGroup {
            DashboardView()
                .environmentObject(store)
                .tint(Theme.ink)
        }
    }
}
