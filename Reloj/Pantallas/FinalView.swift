import MarcadorCore
import SwiftUI

struct FinalView: View {
    let estado: Estado

    @Environment(Modelo.self) private var modelo

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                Text(estado.ganador == .nosotros ? "¡Hemos ganado!" : "Han ganado ellos")
                    .font(.headline)
                    .foregroundStyle((estado.ganador ?? .nosotros).colorDeTexto)
                Text(estado.juegosTerminados.map(\.texto).joined(separator: "  "))
                    .font(.system(size: 44, weight: .bold, design: .rounded).monospacedDigit())
                    .minimumScaleFactor(0.4)
                    .lineLimit(1)
                Button("Guardar partido") {
                    Task { await modelo.guardarYTerminar() }
                }
                .buttonStyle(BotonCristal(principal: true))
                Button("Deshacer") { modelo.deshacer() }
                    .buttonStyle(BotonCristal())
                    .accessibilityLabel("Deshacer el último punto")
            }
            .padding(.horizontal, 4)
        }
        .background {
            let color = (estado.ganador ?? .nosotros).color
            Fondo(arriba: color, abajo: color)
        }
    }
}
