import SwiftUI

/// Estructura principal: tres pestañas y el reproductor pequeño siempre visible.
struct RootView: View {
    @Environment(LibraryStore.self) private var library
    @State private var isPlayerPresented = false

    var body: some View {
        TabView {
            LibraryView()
                .tabItem {
                    Label("Canciones", systemImage: "music.note.list")
                }
                .modifier(MiniPlayerInset(isPlayerPresented: $isPlayerPresented))

            AlbumsView()
                .tabItem {
                    Label("Álbumes", systemImage: "square.stack")
                }
                .modifier(MiniPlayerInset(isPlayerPresented: $isPlayerPresented))

            SettingsView()
                .tabItem {
                    Label("Ajustes", systemImage: "gearshape")
                }
                .modifier(MiniPlayerInset(isPlayerPresented: $isPlayerPresented))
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
