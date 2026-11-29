import SwiftUI

/// Pantalla completa del reproductor.
///
/// Se presenta con `NavigationStack` y barra de herramientas superior que
/// contiene el botón "Cerrar". El layout respeta el safe area y los textos
/// se truncan con puntos suspensivos cuando son demasiado largos.
struct PlayerView: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss
    @State private var dragPosition: Double?

    var body: some View {
        ZStack {
            backdrop

            NavigationStack {
                VStack(spacing: 20) {
                    ArtworkView(data: player.currentTrack?.artwork, cornerRadius: 22)
                        .frame(maxWidth: 300)
                        .shadow(color: .black.opacity(0.35), radius: 24, y: 12)

                    titles

                    progressPanel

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

    private var titles: some View {
        VStack(spacing: 6) {
            Text(player.currentTrack?.title ?? "Sin reproducción")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .truncationMode(.tail)
            Text(player.currentTrack?.displayArtist ?? "")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Text(player.currentTrack?.displayAlbum ?? "Álbum desconocido")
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
                    .frame(width: 40, height: 40)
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
                    .frame(width: 40, height: 40)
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
