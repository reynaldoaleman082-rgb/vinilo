import SwiftUI

/// Inserta el reproductor pequeño al pie de una vista con scroll.
///
/// El modificador se aplica a la vista que hace scroll (`List`, `ScrollView` o
/// `Form`), no al `TabView` ni al `NavigationStack`:
///
/// - Sobre el `TabView`, el inset se dibuja encima de la barra de pestañas y la
///   tapa en cuanto empieza la reproducción.
/// - Sobre el `NavigationStack`, el reproductor se dibuja bien, pero la lista
///   de dentro no recibe el hueco y la última canción queda debajo de él.
///
/// Aplicado a la propia vista con scroll, SwiftUI convierte el inset en margen
/// del contenido: la última fila se puede desplazar por encima del reproductor
/// y queda siempre accesible.
struct MiniPlayerInset: ViewModifier {
    @Environment(PlayerStore.self) private var player
    @Environment(PlayerSheet.self) private var sheet

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            if player.currentTrack != nil {
                MiniPlayerView {
                    sheet.isPresented = true
                }
            }
        }
    }
}
