import SwiftUI

/// Barra pequeña sobre las pestañas con la canción actual.
struct MiniPlayerView: View {
    @Environment(PlayerStore.self) private var player
    let onOpen: () -> Void

    var body: some View {
        if let track = player.currentTrack {
            VStack(spacing: 0) {
                ProgressView(value: progress)
                    .progressViewStyle(.linear)
                    .tint(.accentColor)
                    .accessibilityLabel("Progreso de la canción")

                HStack(spacing: 12) {
                    // Botón real para abrir el reproductor completo. Antes era un
                    // `onTapGesture` sobre toda la barra, que además se disparaba
                    // al pulsar "reproducir" o "siguiente".
                    Button(action: onOpen) {
                        HStack(spacing: 12) {
                            ArtworkView(data: track.artwork, fixedSize: 36, cornerRadius: 6)

                            VStack(alignment: .leading, spacing: 1) {
                                Text(track.title)
                                    .font(.footnote.weight(.semibold))
                                    .lineLimit(1)
                                Text(track.displayArtist)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Abrir reproductor: \(track.title)")

                    Spacer(minLength: 4)

                    Button {
                        player.togglePlayPause()
                    } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill")
                            .font(.title3)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(player.isPlaying ? "Pausar" : "Reproducir")

                    Button {
                        player.next()
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.body)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Siguiente")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .background(.bar)
        }
    }

    private var progress: Double {
        guard player.duration > 0 else { return 0 }
        return min(max(player.elapsed / player.duration, 0), 1)
    }
}
