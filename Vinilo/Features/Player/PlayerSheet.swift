import Observation

/// Estado compartido para abrir el reproductor a pantalla completa.
///
/// Vive en el entorno porque el reproductor pequeño se dibuja dentro de cada
/// pantalla con scroll (lista de canciones, álbumes, detalle de álbum y
/// ajustes), pero la hoja del reproductor se presenta una sola vez desde
/// `RootView`.
@MainActor
@Observable
final class PlayerSheet {
    var isPresented = false
}
