import SwiftUI

/// Carátula con hueco reservado, para que las filas no salten al cargar.
///
/// - `fixedSize`: tamaño fijo en puntos. Si es `nil`, ocupa un cuadrado que
///   se adapta al contenedor (rejilla de álbumes).
struct ArtworkView: View {
    let data: Data?
    var fixedSize: CGFloat? = nil
    var cornerRadius: CGFloat = 8

    var body: some View {
        Group {
            if let fixedSize {
                content
                    .frame(width: fixedSize, height: fixedSize)
            } else {
                Rectangle()
                    .fill(Color.clear)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay { content }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        if let data, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
        } else {
            ZStack {
                LinearGradient(
                    colors: [
                        Color.accentColor.opacity(0.65),
                        Color.accentColor.opacity(0.25)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "music.note")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
            }
        }
    }
}
