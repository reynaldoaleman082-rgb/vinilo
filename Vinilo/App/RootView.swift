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
        // El reproductor se presenta como una hoja grande abajo, con la barra
        // de navegación y el botón "cerrar" en la parte superior derecha.
        .sheet(isPresented: $playerSheet.isPresented) {
            PlayerView()
                .presentationDetents([.large])
        }
        .task {
            // Se carga una sola vez al abrir la app.
            await library.reload()
        }
    }
}
