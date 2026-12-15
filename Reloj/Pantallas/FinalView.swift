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
                Text(estado.juegosTerminados.map(\.texto).joined(separator: "  "))
                    .font(.title2.bold().monospacedDigit())
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Button("Guardar partido") {
                    Task { await modelo.guardarYTerminar() }
                }
                .tint(.green)
                Button("Deshacer último punto") { modelo.deshacer() }
            }
        }
    }
}
