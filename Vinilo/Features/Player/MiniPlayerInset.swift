import SwiftUI

/// Inserta el reproductor pequeño al pie del contenido de una pestaña.
///
/// Importante: el inset se aplica al contenido de cada pestaña, nunca al
/// `TabView` entero. Si se aplica al `TabView`, SwiftUI coloca el inset
/// encima de la barra de pestañas y la deja oculta en cuanto hay
/// reproducción, porque el reproductor pequeño solo existe mientras suena
/// una canción.
struct MiniPlayerInset: ViewModifier {
    @Environment(PlayerStore.self) private var player
    @Binding var isPlayerPresented: Bool

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            if player.currentTrack != nil {
                MiniPlayerView {
                    isPlayerPresented = true
                }
            }
        }
    }
}
