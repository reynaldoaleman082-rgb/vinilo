import SwiftUI

/// Reproductor pequeño flotante, sobre las pestañas.
///
/// Es una pieza de cristal suelta (no pegada a los bordes): así se ve el
/// contenido de la lista pasar por detrás y el cristal tiene algo real que
/// refractar mientras se hace scroll.
struct MiniPlayerView: View {
    @Environment(PlayerStore.self) private var player
    let onOpen: () -> Void

    var body: some View {
        if let track = player.currentTrack {
            VStack(spacing: 2) {
                HStack(spacing: 8) {
                    // Botón real para abrir el reproductor completo. Antes era un
                    // `onTapGesture` sobre toda la barra, que además se disparaba
                    // al pulsar "reproducir" o "siguiente".
                    Button(action: onOpen) {
                        HStack(spacing: 12) {
                            ArtworkView(data: track.artwork, fixedSize: 38, cornerRadius: 9)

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
                        // Todo el bloque (portada + textos) abre el reproductor,
                        // no solo los píxeles dibujados.
                        .contentShape(Rectangle())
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
                            // `.plain` solo hace táctil el glifo: con esto
                            // responde toda la zona de 44 pt.
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(player.isPlaying ? "Pausar" : "Reproducir")

                    Button {
                        player.next()
                    } label: {
                        Image(systemName: "forward.fill")
                            .font(.body)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Siguiente")
                }
                // Mismos márgenes a izquierda y derecha que la barra de
                // progreso: antes había 10/4 arriba y 14/14 abajo, y el
                // contenido parecía descentrado dentro del cristal.
                .padding(.horizontal, 12)
                .padding(.top, 8)

                progressBar
                    .padding(.horizontal, 12)
                    .padding(.bottom, 10)
            }
            .glassSurface(cornerRadius: 26)
            .padding(.horizontal, 10)
            // Un poco de aire respecto a la barra de pestañas.
            .padding(.bottom, 10)
        }
    }

    /// Línea fina de progreso dentro del propio cristal.
    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.primary.opacity(0.15))
                Capsule()
                    .fill(Color.accentColor)
                    .frame(width: max(0, geometry.size.width * progress))
            }
        }
        .frame(height: 3)
        .accessibilityElement()
        .accessibilityLabel("Progreso de la canción")
        .accessibilityValue("\(Int(progress * 100)) por ciento")
    }

    private var progress: Double {
        guard player.duration > 0 else { return 0 }
        return min(max(player.elapsed / player.duration, 0), 1)
    }
}
