import SwiftUI

/// Pantalla completa del reproductor.
///
/// Se presenta como `fullScreenCover`, así que no necesita `NavigationStack`.
/// El fondo y el contenido conviven en un `ZStack` y el cierre es un botón
/// propio, colocado arriba a la derecha.
///
/// El tamaño se adapta al dispositivo y al contenido: la carátula es cuadrada
/// con un tope, los textos usan estilos dinámicos y los botones conservan un
/// mínimo de 44 pt sin crecer con el texto del sistema. Se mide la pantalla con
/// `onGeometryChange` (un `GeometryReader` envolviendo daba 0 de alto al primer
/// render y podía dejar la carátula diminuta).
struct PlayerView: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var dragPosition: Double?
    @State private var screenSize: CGSize = .zero

    var body: some View {
        ZStack {
            backdrop

            VStack(spacing: 0) {
                closeButton
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.bottom, isCompact ? 4 : 10)

                artwork
                    .padding(.top, isCompact ? 6 : 12)

                titles
                    .padding(.top, isCompact ? 12 : 18)
                    .padding(.horizontal, isCompact ? 8 : 16)

                Spacer(minLength: isCompact ? 8 : 20)

                progressPanel
                    .padding(.horizontal, isCompact ? 4 : 16)

                controls
                    .padding(.top, isCompact ? 14 : 26)
                    .padding(.bottom, isCompact ? 4 : 12)
            }
            .padding(.horizontal, isCompact ? 16 : 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onGeometryChange(for: CGSize.self) { geometry in
            geometry.size
        } action: { newSize in
            screenSize = newSize
        }
        .preferredColorScheme(.dark)
    }

    /// En pantallas bajas o con texto muy ampliado se compacta el layout para
    /// que no se corten los controles. Si aún no hay medida, se asume pantalla
    /// normal para no arrancar con una carátula diminuta.
    private var isCompact: Bool {
        guard screenSize != .zero else { return false }
        return screenSize.height < 700 || dynamicTypeSize >= .xxLarge
    }

    private var artworkSide: CGFloat {
        guard screenSize != .zero else { return 280 }
        let ratio: CGFloat = isCompact ? 0.32 : 0.40
        let limit: CGFloat = isCompact ? 220 : 300
        return min(max(screenSize.height * ratio, 120), limit)
    }

    /// Carátula desenfocada de fondo, o degradado si la canción no tiene arte.
    @ViewBuilder
    private var backdrop: some View {
        if let data = player.currentTrack?.artwork, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .blur(radius: 60, opaque: true)
                .overlay(Color.black.opacity(0.55))
                .ignoresSafeArea()
        } else {
            LinearGradient(
                colors: [Color.accentColor.opacity(0.55), Color.black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }

    private var closeButton: some View {
        Button { dismiss() } label: {
            Image(systemName: "xmark")
                .font(.system(size: isCompact ? 13 : 15, weight: .semibold))
                .frame(width: 44, height: 44)
        }
        .glassButtonStyle()
        .accessibilityLabel("Cerrar reproductor")
    }

    private var artwork: some View {
        ArtworkView(data: player.currentTrack?.artwork, cornerRadius: isCompact ? 16 : 22)
            .frame(width: artworkSide, height: artworkSide)
            .shadow(color: .black.opacity(0.35), radius: isCompact ? 16 : 24, y: 10)
    }

    private var titles: some View {
        VStack(spacing: isCompact ? 4 : 6) {
            Text(player.currentTrack?.title ?? "Sin reproducción")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(isCompact ? 1 : 2)
            Text(player.currentTrack?.displayArtist ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(player.currentTrack?.displayAlbum ?? "")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    /// Progreso y tiempos dentro de una pieza de cristal.
    private var progressPanel: some View {
        VStack(spacing: 4) {
            Slider(
                value: Binding(
                    get: { dragPosition ?? player.elapsed },
                    set: { dragPosition = $0 }
                ),
                in: 0...max(player.duration, 0.01),
                onEditingChanged: { isEditing in
                    // Al soltar el dedo se aplica la posición elegida.
                    if !isEditing, let position = dragPosition {
                        player.seek(to: position)
                        dragPosition = nil
                    }
                }
            )
            .tint(.accentColor)
            .accessibilityLabel("Posición de la canción")

            HStack {
                Text(Self.formattedTime(dragPosition ?? player.elapsed))
                Spacer()
                Text(Self.formattedTime(player.duration))
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, isCompact ? 12 : 16)
        .padding(.top, isCompact ? 8 : 10)
        .padding(.bottom, isCompact ? 10 : 12)
        .glassSurface(cornerRadius: isCompact ? 18 : 22)
    }

    /// Botones sueltos de cristal. Van fuera del panel para no apilar cristal
    /// sobre cristal, que es justo lo que Apple desaconseja.
    private var controls: some View {
        HStack(spacing: isCompact ? 6 : 10) {
            Button {
                player.toggleShuffle()
            } label: {
                Image(systemName: "shuffle")
                    .font(.body)
                    .frame(width: 44, height: 44)
                    .foregroundStyle(player.isShuffleEnabled ? Color.accentColor : Color.primary)
            }
            .glassButtonStyle()
            .accessibilityLabel("Aleatorio")
            .accessibilityValue(player.isShuffleEnabled ? "Activado" : "Desactivado")

            Button {
                player.previous()
            } label: {
                Image(systemName: "backward.fill")
                    .font(.title3)
                    .frame(width: isCompact ? 46 : 54, height: isCompact ? 46 : 54)
            }
            .glassButtonStyle()
            .accessibilityLabel("Anterior")

            Button {
                player.togglePlayPause()
            } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: isCompact ? 26 : 30, weight: .semibold))
                    .frame(width: isCompact ? 60 : 68, height: isCompact ? 60 : 68)
            }
            .glassButtonStyle(prominent: true)
            .accessibilityLabel(player.isPlaying ? "Pausar" : "Reproducir")

            Button {
                player.next()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.title3)
                    .frame(width: isCompact ? 46 : 54, height: isCompact ? 46 : 54)
            }
            .glassButtonStyle()
            .accessibilityLabel("Siguiente")

            Button {
                player.cycleRepeatMode()
            } label: {
                Image(systemName: player.repeatMode.symbolName)
                    .font(.body)
                    .frame(width: 44, height: 44)
                    .foregroundStyle(player.repeatMode.isEnabled ? Color.accentColor : Color.primary)
            }
            .glassButtonStyle()
            .accessibilityLabel("Repetir")
            .accessibilityValue(Self.repeatDescription(player.repeatMode))
        }
    }

    private static func formattedTime(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite, seconds >= 0 else { return "0:00" }
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }

    private static func repeatDescription(_ mode: RepeatMode) -> String {
        switch mode {
        case .off: return "Desactivado"
        case .all: return "Toda la lista"
        case .one: return "Una canción"
        }
    }
}
