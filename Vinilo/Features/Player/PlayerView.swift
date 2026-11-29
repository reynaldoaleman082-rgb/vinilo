import SwiftUI

/// Reproductor grande: se presenta como hoja `.large` desde `RootView`.
/// El botón "Cerrar" va visible arriba, el progreso lleva relleno de color y
/// los controles quedan en la parte inferior con margen del safe area.
struct PlayerView: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss
    @State private var dragPosition: Double?

    var body: some View {
        ZStack {
            backdrop

            NavigationStack {
                VStack(spacing: 16) {
                    closeButton

                    ArtworkView(data: player.currentTrack?.artwork, cornerRadius: 22)
                        .frame(maxWidth: 300)
                        .shadow(color: .black.opacity(0.35), radius: 24, y: 12)

                    titles

                    progressPanel

                    Spacer(minLength: 12)

                    controls
                }
                .padding(.horizontal, 24)
                .padding(.top, 6)
                .padding(.bottom, 28)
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

    /// Cierre explícito: la barra de navegación de una hoja grande no lo muestra.
    private var closeButton: some View {
        HStack {
            Spacer()
            Button {
                dismiss()
            } label: {
                Label("Cerrar", systemImage: "xmark")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
            }
            .glassButtonStyle()
            .accessibilityLabel("Cerrar reproductor")
        }
    }

    private var titles: some View {
        VStack(spacing: 5) {
            Text(player.currentTrack?.title ?? "Sin reproducción")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity)

            Text(player.currentTrack?.displayArtist ?? "Artista desconocido")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity)

            Text(player.currentTrack?.displayAlbum ?? "Álbum desconocido")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity)
        }
    }

    /// Progreso dibujado a mano para que el segmento activo siempre se vea.
    private var progressPanel: some View {
        VStack(spacing: 8) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.22))

                    Capsule()
                        .fill(Color.accentColor)
                        .frame(
                            width: max(
                                0,
                                geometry.size.width * progressFraction(width: geometry.size.width)
                            )
                        )
                }
                .frame(height: 6)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard geometry.size.width > 0 else { return }
                            let x = min(max(value.location.x, 0), geometry.size.width)
                            dragPosition = (x / geometry.size.width) * max(player.duration, 0.01)
                        }
                        .onEnded { _ in
                            if let position = dragPosition {
                                player.seek(to: position)
                            }
                            dragPosition = nil
                        }
                )
            }
            .frame(height: 6)
            .accessibilityLabel("Posición de la canción")
            .accessibilityValue(
                "\(Self.formattedTime(dragPosition ?? player.elapsed)) de \(Self.formattedTime(player.duration))"
            )
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    player.seek(to: min(player.elapsed + 5, player.duration))
                case .decrement:
                    player.seek(to: max(player.elapsed - 5, 0))
                }
            }

            HStack {
                Text(Self.formattedTime(dragPosition ?? player.elapsed))
                Spacer()
                Text(Self.formattedTime(player.duration))
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .glassSurface(cornerRadius: 22)
    }

    private func progressFraction(width: CGFloat) -> CGFloat {
        guard width > 0, player.duration > 0 else { return 0 }
        let elapsed = dragPosition ?? player.elapsed
        return min(max(CGFloat(elapsed / player.duration), 0), 1)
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
