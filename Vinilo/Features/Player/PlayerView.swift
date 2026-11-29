import SwiftUI

/// Pantalla completa del reproductor.
///
/// Se presenta con `fullScreenCover` desde `RootView`. Tras revisar una captura
/// real se compactó: la carátula tiene un tope de 200 pt, los títulos bajaron
/// de `.title3` a `.headline`, el botón central pasó de 68 a 56 pt y se quitó
/// el `Spacer` que dejaba un gran hueco entre la carátula y los controles. El
/// contenido queda agrupado en el centro y el cierre va arriba a la derecha.
struct PlayerView: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var dragPosition: Double?

    var body: some View {
        ZStack {
            backdrop

            VStack(spacing: 0) {
                artwork
                    .padding(.bottom, 12)

                titles

                progressPanel
                    .padding(.top, 22)
                    .padding(.horizontal, 8)

                controls
                    .padding(.top, 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            closeButton
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.trailing, 16)
                .padding(.top, 8)
        }
        .preferredColorScheme(.dark)
    }

    private var compact: Bool {
        dynamicTypeSize >= .xxLarge
    }

    private var artworkSide: CGFloat {
        compact ? 176 : 200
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
                .font(.system(size: 13, weight: .semibold))
                .frame(width: 44, height: 44)
        }
        .glassButtonStyle()
        .accessibilityLabel("Cerrar reproductor")
    }

    private var artwork: some View {
        ArtworkView(data: player.currentTrack?.artwork, cornerRadius: 16)
            .frame(width: artworkSide, height: artworkSide)
            .shadow(color: .black.opacity(0.35), radius: 16, y: 8)
    }

    private var titles: some View {
        VStack(spacing: 3) {
            Text(player.currentTrack?.title ?? "Sin reproducción")
                .font(.headline)
                .multilineTextAlignment(.center)
                .lineLimit(2)
            Text(player.currentTrack?.displayArtist ?? "")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
            Text(player.currentTrack?.displayAlbum ?? "")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 24)
    }

    /// Progreso y tiempos dentro de una pieza de cristal.
    private var progressPanel: some View {
        VStack(spacing: 2) {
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
            .font(.caption2.monospacedDigit())
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .glassSurface(cornerRadius: 18)
    }

    /// Botones sueltos de cristal, fuera del panel para no apilar cristal.
    private var controls: some View {
        HStack(spacing: 8) {
            Button {
                player.toggleShuffle()
            } label: {
                Image(systemName: "shuffle")
                    .font(.footnote)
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
                    .font(.subheadline)
                    .frame(width: 44, height: 44)
            }
            .glassButtonStyle()
            .accessibilityLabel("Anterior")

            Button {
                player.togglePlayPause()
            } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 24, weight: .semibold))
                    .frame(width: 56, height: 56)
            }
            .glassButtonStyle(prominent: true)
            .accessibilityLabel(player.isPlaying ? "Pausar" : "Reproducir")

            Button {
                player.next()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.subheadline)
                    .frame(width: 44, height: 44)
            }
            .glassButtonStyle()
            .accessibilityLabel("Siguiente")

            Button {
                player.cycleRepeatMode()
            } label: {
                Image(systemName: player.repeatMode.symbolName)
                    .font(.footnote)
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
