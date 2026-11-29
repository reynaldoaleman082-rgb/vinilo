import SwiftUI

/// Pantalla completa del reproductor.
///
/// No usa `NavigationStack`: su fondo opaco tapaba la carátula desenfocada que
/// hay detrás del cristal. Aquí el fondo y el contenido conviven en un
/// `ZStack` y el cierre es un botón propio, colocado arriba a la derecha.
///
/// El `Spacer` va entre los títulos y el progreso (no al final): así la
/// carátula queda arriba y los controles cerca del pie, sin hueco muerto.
struct PlayerView: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss
    @State private var dragPosition: Double?

    var body: some View {
        ZStack {
            backdrop

            VStack(spacing: 0) {
                closeButton
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.bottom, 8)

                artwork

                titles
                    .padding(.top, 18)

                Spacer(minLength: 16)

                progressPanel

                controls
                    .padding(.top, 26)
                    .padding(.bottom, 10)
            }
            .padding(.horizontal, 24)
        }
        .preferredColorScheme(.dark)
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
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 44, height: 44)
        }
        .glassButtonStyle()
        .accessibilityLabel("Cerrar reproductor")
    }

    private var artwork: some View {
        ArtworkView(data: player.currentTrack?.artwork, cornerRadius: 22)
            .frame(maxWidth: 280)
            .shadow(color: .black.opacity(0.35), radius: 24, y: 12)
            .padding(.top, 12)
    }

    private var titles: some View {
        VStack(spacing: 6) {
            Text(player.currentTrack?.title ?? "Sin reproducción")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
            Text(player.currentTrack?.displayArtist ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(player.currentTrack?.displayAlbum ?? "")
                .font(.caption)
                .foregroundStyle(.secondary)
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
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .glassSurface(cornerRadius: 22)
    }

    /// Botones sueltos de cristal. Van fuera del panel para no apilar cristal
    /// sobre cristal, que es justo lo que Apple desaconseja.
    private var controls: some View {
        HStack(spacing: 10) {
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
                    .frame(width: 54, height: 54)
            }
            .glassButtonStyle()
            .accessibilityLabel("Anterior")

            Button {
                player.togglePlayPause()
            } label: {
                Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 32, weight: .semibold))
                    .frame(width: 72, height: 72)
            }
            .glassButtonStyle(prominent: true)
            .accessibilityLabel(player.isPlaying ? "Pausar" : "Reproducir")

            Button {
                player.next()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.title3)
                    .frame(width: 54, height: 54)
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
