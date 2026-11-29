import SwiftUI

@main
struct ViniloApp: App {
    @State private var library = LibraryStore()
    @State private var player = PlayerStore()
    @State private var playerSheet = PlayerSheet()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(library)
                .environment(player)
                .environment(playerSheet)
        }
    }
}
