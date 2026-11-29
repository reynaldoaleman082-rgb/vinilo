import SwiftUI

/// Superficie de cristal del sistema.
///
/// En iOS 26 o posterior aplica Liquid Glass (`glassEffect`): el sistema
/// transparenta, refracta y distorsiona en tiempo real lo que hay detrás,
/// incluido el contenido que se mueve al hacer scroll. Es el único cristal
/// «de verdad»; la refracción no se puede imitar con un material ni con una
/// opacidad.
///
/// En iOS 17–25 esa API no existe, así que se usa un material translúcido con
/// un borde fino: se parece al cristal, pero no refracta.
struct GlassSurface: ViewModifier {
    var cornerRadius: CGFloat = 24
    var tint: Color?
    var interactive = false

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.glassEffect(glass, in: shape)
        } else {
            content
                .background(.ultraThinMaterial, in: shape)
                .overlay(shape.strokeBorder(.white.opacity(0.18), lineWidth: 1))
                .shadow(color: .black.opacity(0.18), radius: 12, y: 4)
        }
    }

    /// Configuración del cristal. Solo existe en iOS 26+.
    @available(iOS 26.0, *)
    private var glass: Glass {
        var glass: Glass = .regular
        if let tint {
            glass = glass.tint(tint)
        }
        if interactive {
            glass = glass.interactive()
        }
        return glass
    }
}

extension View {
    /// Cristal del sistema, con alternativa para iOS 17–25.
    ///
    /// - Parameters:
    ///   - cornerRadius: radio de las esquinas continuas.
    ///   - tint: color opcional del cristal.
    ///   - interactive: hace que el cristal reaccione al toque (solo iOS 26+).
    func glassSurface(
        cornerRadius: CGFloat = 24,
        tint: Color? = nil,
        interactive: Bool = false
    ) -> some View {
        modifier(GlassSurface(cornerRadius: cornerRadius, tint: tint, interactive: interactive))
    }

    /// Estilo de botón de cristal, con alternativa para iOS 17–25.
    @ViewBuilder
    func glassButtonStyle(prominent: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            if prominent {
                buttonStyle(.glassProminent)
            } else {
                buttonStyle(.glass)
            }
        } else {
            if prominent {
                buttonStyle(.borderedProminent)
            } else {
                buttonStyle(.borderless)
            }
        }
    }
}
