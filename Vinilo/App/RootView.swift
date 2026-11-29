import SwiftUI

/// Estructura principal: tres pestañas y el reproductor pequeño siempre visible.
///
/// El reproductor pequeño no se inserta aquí: cada pantalla con scroll lo
/// coloca con `MiniPlayerInset` para que su contenido reserve el hueco.
struct RootView: View {
    @Environment(LibraryStore.self) private var library
    @Environment(PlayerSheet.self) private var playerSheet

    var body: some View {
        @Bindable var playerSheet = playerSheet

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
        // El reproductor ocupa la pantalla completa. Con `.sheet` se veía como
        // una hoja de detalle (grande, con asa y márgenes); así se presenta a
        // pantalla completa y el layout propio de PlayerView manda.
        .fullScreenCover(isPresented: $playerSheet.isPresented) {
            PlayerView()
        }
        .task {
            // Se carga una sola vez al abrir la app.
            await library.reload()
        }
    }
}
