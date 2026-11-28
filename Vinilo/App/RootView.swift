import SwiftUI

/// Estructura principal: tres pestañas y el reproductor pequeño siempre visible.
struct RootView: View {
    @Environment(LibraryStore.self) private var library
    @Environment(PlayerStore.self) private var player
    @State private var isPlayerPresented = false

    var body: some View {
        TabView {
            LibraryView()
                .tabItem {
                    Label("Canciones", systemImage: "music.note.list")
                }

            AlbumsView()
                .tabItem {
                    Label("Álbumes", systemImage: "square.stack")
                }

            SettingsView()
                .tabItem {
                    Label("Ajustes", systemImage: "gearshape")
                }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if player.currentTrack != nil {
                MiniPlayerView {
                    isPlayerPresented = true
                }
            }
        }
        .sheet(isPresented: $isPlayerPresented) {
            PlayerView()
                .presentationDetents([.large])
        }
        .task {
            // Se carga una sola vez al abrir la app.
            await library.reload()
        }
    }
}
