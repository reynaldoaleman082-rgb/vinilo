import SwiftUI

/// Pantalla completa del reproductor.
struct PlayerView: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss
    @State private var dragPosition: Double?

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                ArtworkView(data: player.currentTrack?.artwork, cornerRadius: 20)
                    .frame(maxWidth: 320)
                    .shadow(color: .black.opacity(0.25), radius: 20, y: 10)

                titles

                progressSection

                controls

                Spacer(minLength: 0)
            }
            .padding(24)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") { dismiss() }
                }
            }
        }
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

    private var progressSection: some View {
        VStack(spacing: 8) {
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
    }

    private var controls: some View {
        HStack(spacing: 22) {
            Button {
                player.toggleShuffle()
            } label: {
                Image(systemName: "shuffle")
                    .font(.body)
                    .frame(width: 32, height: 44)
                    .foregroundStyle(player.isShuffleEnabled ? Color.accentColor : Color.secondary)
            }
            .accessibilityLabel("Aleatorio")
            .accessibilityValue(player.isShuffleEnabled ? "Activado" : "Desactivado")

            Button {
                player.previous()
            } label: {
                Image(systemName: "backward.fill")
                    .font(.title2)
                    .frame(width: 40, height: 44)
            }
            .accessibilityLabel("Anterior")

            Button {
                player.togglePlayPause()
            } label: {
                Image(systemName: player.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 60))
                    .frame(width: 68, height: 68)
            }
            .accessibilityLabel(player.isPlaying ? "Pausar" : "Reproducir")

            Button {
                player.next()
            } label: {
                Image(systemName: "forward.fill")
                    .font(.title2)
                    .frame(width: 40, height: 44)
            }
            .accessibilityLabel("Siguiente")

            Button {
                player.cycleRepeatMode()
            } label: {
                Image(systemName: player.repeatMode.symbolName)
                    .font(.body)
                    .frame(width: 32, height: 44)
                    .foregroundStyle(player.repeatMode.isEnabled ? Color.accentColor : Color.secondary)
            }
            .accessibilityLabel("Repetir")
            .accessibilityValue(Self.repeatDescription(player.repeatMode))
        }
        .buttonStyle(.plain)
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
