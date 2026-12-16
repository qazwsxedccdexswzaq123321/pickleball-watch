import MarcadorCore
import SwiftUI

struct HistorialView: View {
    @Environment(Modelo.self) private var modelo

    var body: some View {
        List {
            ForEach(modelo.historial) { guardado in
                let estado = guardado.partido.estado
                VStack(alignment: .leading) {
                    Text(estado.ganador == .nosotros ? "Victoria" : "Derrota")
                        .font(.headline)
                        .foregroundStyle((estado.ganador ?? .nosotros).colorDeTexto)
                    Text(estado.juegosTerminados.map(\.texto).joined(separator: "  "))
                        .monospacedDigit()
                    Text(guardado.fecha, format: .dateTime.day().month().hour().minute())
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .onDelete { modelo.borrarDelHistorial($0) }
        }
        .overlay {
            if modelo.historial.isEmpty {
                Text("Aquí verás los partidos que guardes.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
        }
        .containerBackground(for: .navigation) { Fondo() }
        .navigationTitle("Historial")
    }
}
