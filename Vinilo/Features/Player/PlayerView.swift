import SwiftUI

/// Reproductor grande: se presenta como hoja `.large` desde `RootView`.
/// Diseño minimalista: fondo sólido que sigue el modo claro/oscuro del sistema,
/// sin sombras ni cristal, tipografía del sistema y controles planos.
struct PlayerView: View {
    @Environment(\.dismiss) private var dismiss

    private var background: Color {
        Color(uiColor: .systemBackground)
    }

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            PlayerContent(onClose: { dismiss() })
        }
        .presentationBackground(background)
    }
}

/// Contenido del reproductor, separado de la hoja para poder renderizarlo en
/// las pruebas de snapshot.
struct PlayerContent: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let onClose: () -> Void
    /// Las pruebas de snapshot lo desactivan: ImageRenderer no dibuja ScrollView.
    var allowsScroll = true

    var body: some View {
        Group {
            if allowsScroll && dynamicTypeSize.isAccessibilitySize {
                // Con texto muy grande el contenido no cabe: se permite scroll
                // en lugar de recortar la carátula o los controles.
                ScrollView { content }
            } else {
                content
            }
        }
    }

    private var content: some View {
        VStack(spacing: 0) {
            closeButton

            Spacer(minLength: 16)

            VStack(spacing: 24) {
                ArtworkView(data: player.currentTrack?.artwork, cornerRadius: 16)
                    .frame(maxWidth: 340, maxHeight: 340)

                titles

                progress
            }
            .frame(maxWidth: 340)

            Spacer(minLength: 16)

            controls
                .frame(maxWidth: 340)
        }
        .padding(.horizontal, 24)
        .padding(.top, 4)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
    }

    /// Cierre discreto: solo el icono, con 44 pt de área táctil.
    private var closeButton: some View {
        HStack {
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .medium))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .accessibilityLabel("Cerrar reproductor")
        }
    }

    private var titles: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(player.currentTrack?.title ?? "Sin reproducción")
                .font(.title3.weight(.semibold))
                // Una sola línea: si el nombre es largo se corta con "..." en
                // lugar de empujar el resto del reproductor.
                .lineLimit(1)
                .truncationMode(.tail)

            Text(player.currentTrack?.displayArtist ?? "Artista desconocido")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)

            Text(player.currentTrack?.displayAlbum ?? "Álbum desconocido")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Progreso fino y plano, sin panel ni sombras. El punto aparece solo
    /// mientras se arrastra.
    private var progress: some View {
        VStack(spacing: 6) {
            GeometryReader { geometry in
                let fill = max(0, geometry.size.width * progressFraction(width: geometry.size.width))

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.primary.opacity(0.15))
                        .frame(height: 4)

                    Capsule()
                        .fill(Color.accentColor)
                        .frame(width: fill, height: 4)

                    if dragPosition != nil {
                        Circle()
                            .fill(Color.primary)
                            .frame(width: 10, height: 10)
                            .offset(x: fill - 5)
                    }
                }
                .frame(maxHeight: .infinity)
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
            .frame(height: 44)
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
            .font(.caption2.monospacedDigit())
            .foregroundStyle(.secondary)
        }
    }

    @State private var dragPosition: Double?

    private func progressFraction(width: CGFloat) -> CGFloat {
        guard width > 0, player.duration > 0 else { return 0 }
        let elapsed = dragPosition ?? player.elapsed
        return min(max(CGFloat(elapsed / player.duration), 0), 1)
    }

    /// Controles planos, sin fondos, con área táctil de al menos 44 pt.
    private var controls: some View {
        HStack {
            controlButton(systemName: "shuffle", size: 18, tap: 44) {
                player.toggleShuffle()
            }
            .foregroundStyle(player.isShuffleEnabled ? Color.accentColor : Color.primary)
            .accessibilityLabel("Aleatorio")
            .accessibilityValue(player.isShuffleEnabled ? "Activado" : "Desactivado")

            Spacer()

            controlButton(systemName: "backward.fill", size: 24, tap: 44) {
                player.previous()
            }
            .foregroundStyle(Color.primary)
            .accessibilityLabel("Anterior")

            Spacer()

            controlButton(
                systemName: player.isPlaying ? "pause.fill" : "play.fill",
                size: 34,
                tap: 56
            ) {
                player.togglePlayPause()
            }
            .foregroundStyle(Color.primary)
            .accessibilityLabel(player.isPlaying ? "Pausar" : "Reproducir")

            Spacer()

            controlButton(systemName: "forward.fill", size: 24, tap: 44) {
                player.next()
            }
            .foregroundStyle(Color.primary)
            .accessibilityLabel("Siguiente")

            Spacer()

            controlButton(systemName: player.repeatMode.symbolName, size: 18, tap: 44) {
                player.cycleRepeatMode()
            }
            .foregroundStyle(player.repeatMode.isEnabled ? Color.accentColor : Color.primary)
            .accessibilityLabel("Repetir")
            .accessibilityValue(Self.repeatDescription(player.repeatMode))
        }
    }

    private func controlButton(
        systemName: String,
        size: CGFloat,
        tap: CGFloat,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size, weight: .medium))
                .frame(width: tap, height: tap)
                .contentShape(Rectangle())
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
