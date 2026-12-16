import MarcadorCore
import SwiftUI

// Colores y cristal de toda la app. Para cambiar el aspecto, empieza aquí.
extension Color {
    /// El amarillo verdoso de la pelota: marca quién saca y la acción principal.
    static let pelota = Color(red: 0.84, green: 1.0, blue: 0.30)
    static let noche = Color(red: 0.01, green: 0.04, blue: 0.06)
    static let esmeralda = Color(red: 0.03, green: 0.46, blue: 0.33)
    static let indigoPista = Color(red: 0.25, green: 0.28, blue: 0.84)
}

extension Equipo {
    var color: Color { self == .nosotros ? .esmeralda : .indigoPista }
    /// Versión clara, para textos sobre fondo oscuro.
    var colorDeTexto: Color {
        self == .nosotros ? .pelota : Color(red: 0.68, green: 0.72, blue: 1.0)
    }
}

/// Noche con dos focos de color. El cristal necesita algo detrás que refractar.
struct Fondo: View {
    var arriba: Color = .indigoPista
    var abajo: Color = .esmeralda

    @Environment(\.isLuminanceReduced) private var pantallaAtenuada

    var body: some View {
        ZStack {
            Color.noche
            RadialGradient(colors: [arriba, arriba.opacity(0.35), .clear],
                           center: .topTrailing, startRadius: 0, endRadius: 210)
            RadialGradient(colors: [abajo, abajo.opacity(0.4), .clear],
                           center: .bottomLeading, startRadius: 0, endRadius: 210)
        }
        .opacity(pantallaAtenuada ? 0 : 1)
        .background(.black)
        .ignoresSafeArea()
    }
}

extension View {
    /// Cristal de watchOS 26. En relojes anteriores, un degradado que lo imita.
    func cristal(_ tinte: Color? = nil, en forma: some InsettableShape) -> some View {
        modifier(Cristal(tinte: tinte, forma: forma))
    }
}

private struct Cristal<Forma: InsettableShape>: ViewModifier {
    let tinte: Color?
    let forma: Forma

    @Environment(\.isLuminanceReduced) private var pantallaAtenuada

    func body(content: Content) -> some View {
        if pantallaAtenuada {
            // Con la muñeca bajada, solo el contorno: gasta menos batería.
            content.overlay { forma.strokeBorder((tinte ?? .white).opacity(0.5), lineWidth: 1) }
        } else if #available(watchOS 26.0, *) {
            content.glassEffect(.regular.tint(tinte?.opacity(0.45)).interactive(), in: forma)
        } else {
            content
                .background((tinte ?? .white).opacity(tinte == nil ? 0.14 : 0.65), in: forma)
                .overlay {
                    forma.strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.45), .white.opacity(0.05)],
                                       startPoint: .top, endPoint: .bottom),
                        lineWidth: 1
                    )
                }
        }
    }
}

/// Botón de cristal a todo el ancho. El principal va en color pelota.
struct BotonCristal: ButtonStyle {
    var principal = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .foregroundStyle(principal ? Color.noche : .white)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 46)
            .background {
                if principal { Capsule().fill(Color.pelota.gradient) }
            }
            .modifier(CristalSi(activo: !principal))
            .contentShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
    }
}

private struct CristalSi: ViewModifier {
    let activo: Bool

    func body(content: Content) -> some View {
        if activo { content.cristal(en: Capsule()) } else { content }
    }
}
