import SwiftUI

/// Reproductor grande: se presenta como hoja `.large` desde `RootView`.
/// El botón "Cerrar" va visible arriba, el progreso tiene un ancho limitado y
/// los controles quedan en la parte inferior con margen del safe area.
struct PlayerView: View {
    @Environment(PlayerStore.self) private var player
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            backdrop

            NavigationStack {
                PlayerContent(onClose: { dismiss() })
                    .environment(player)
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
                // Degradado en vez de un velo fijo: oscurece más la zona de
                // textos y asegura contraste incluso con carátulas claras.
                .overlay(
                    LinearGradient(
                        colors: [Color.black.opacity(0.45), Color.black.opacity(0.78)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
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
}

/// Contenido del reproductor, separado del `NavigationStack` para poder
/// renderizarlo en las pruebas de snapshot.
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
        // Dos separadores flexibles e iguales: el bloque central queda centrado
        // y el hueco entre el progreso y los controles se reparte, en lugar de
        // acumularse entero en un solo punto.
        VStack(spacing: 14) {
            closeButton

            Spacer(minLength: 8)

            ArtworkView(data: player.currentTrack?.artwork, cornerRadius: 22)
                .frame(maxWidth: 345, maxHeight: 345)
                .shadow(color: .black.opacity(0.35), radius: 24, y: 12)

            titles

            progressPanel
                .frame(maxWidth: 320)

            Spacer(minLength: 8)

            controls
        }
        .padding(.horizontal, 24)
        .padding(.top, 6)
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity)
    }

    /// Cierre explícito y opaco: la barra de navegación de una hoja no lo muestra.
    private var closeButton: some View {
        HStack {
            Spacer()
            Button(action: onClose) {
                HStack(spacing: 6) {
                    Image(systemName: "xmark")
                    Text("Cerrar")
                }
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .frame(minHeight: 44)
                .background(Color.black.opacity(0.60), in: Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1))
                .contentShape(Capsule())
            }
            .foregroundStyle(.primary)
            .accessibilityLabel("Cerrar reproductor")
        }
    }

    private var titles: some View {
        VStack(spacing: 5) {
            Text(player.currentTrack?.title ?? "Sin reproducción")
                .font(.title3.weight(.semibold))
                .multilineTextAlignment(.center)
                // Una sola línea: si el nombre es largo se corta con "..." en
                // lugar de empujar el resto del reproductor.
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity)

            Text(player.currentTrack?.displayArtist ?? "Artista desconocido")
                .font(.subheadline)
                .foregroundStyle(Color.white.opacity(0.82))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity)

            Text(player.currentTrack?.displayAlbum ?? "Álbum desconocido")
                .font(.caption)
                .foregroundStyle(Color.white.opacity(0.82))
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity)
        }
    }

    /// Progreso con ancho tope, relleno de color y punto de arrastre visible.
    private var progressPanel: some View {
        VStack(spacing: 8) {
            GeometryReader { geometry in
                let fill = max(0, geometry.size.width * progressFraction(width: geometry.size.width))

                ZStack(alignment: .leading) {
                    // 12 % deja el relleno en 3,1:1 como mínimo sobre la pista,
                    // también si el acento resuelve a azul en vez de naranja.
                    Capsule()
                        .fill(Color.white.opacity(0.12))
                        .frame(height: 8)

                    Capsule()
                        .fill(Color.accentColor)
                        .frame(width: fill, height: 8)

                    Circle()
                        .fill(Color.white)
                        .frame(width: 16, height: 16)
                        .offset(x: fill - 8)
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
            .font(.caption.monospacedDigit())
            .foregroundStyle(Color.white.opacity(0.75))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .glassSurface(cornerRadius: 22)
    }

    @State private var dragPosition: Double?

    private func progressFraction(width: CGFloat) -> CGFloat {
        guard width > 0, player.duration > 0 else { return 0 }
        let elapsed = dragPosition ?? player.elapsed
        return min(max(CGFloat(elapsed / player.duration), 0), 1)
    }

    /// Botones compactos pero con área táctil de al menos 44 pt.
    private var controls: some View {
        HStack(spacing: 8) {
            controlButton(systemName: "shuffle", size: 18, tap: 44) {
                player.toggleShuffle()
            }
            .foregroundStyle(player.isShuffleEnabled ? Color.accentColor : Color.primary)
            .accessibilityLabel("Aleatorio")
            .accessibilityValue(player.isShuffleEnabled ? "Activado" : "Desactivado")

            controlButton(systemName: "backward.fill", size: 24, tap: 44) {
                player.previous()
            }
            // `.borderless` tiñe el icono con el acento: se fija el color para
            // que los cinco controles se lean como un mismo grupo.
            .foregroundStyle(Color.primary)
            .accessibilityLabel("Anterior")

            controlButton(
                systemName: player.isPlaying ? "pause.fill" : "play.fill",
                size: 30,
                tap: 56,
                prominent: true
            ) {
                player.togglePlayPause()
            }
            .accessibilityLabel(player.isPlaying ? "Pausar" : "Reproducir")

            controlButton(systemName: "forward.fill", size: 24, tap: 44) {
                player.next()
            }
            .foregroundStyle(Color.primary)
            .accessibilityLabel("Siguiente")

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
        prominent: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: size, weight: .semibold))
                .frame(width: tap, height: tap)
        }
        .glassButtonStyle(prominent: prominent)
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
