import MarcadorCore
import SwiftUI

/// Pantalla de juego: se toca el equipo que ha ganado la jugada.
/// La corona no hace nada a propósito, porque se mueve sola al jugar.
struct MarcadorView: View {
    let estado: Estado

    @Environment(Modelo.self) private var modelo
    @State private var muestraOpciones = false

    var body: some View {
        VStack(spacing: 4) {
            ZonaEquipo(equipo: .ellos, estado: estado)
            barraCentral
            ZonaEquipo(equipo: .nosotros, estado: estado)
        }
        // Aprovecha la pantalla hasta abajo: cuanto más grande, más fácil acertar.
        .padding(.bottom, 8)
        .ignoresSafeArea(edges: .bottom)
        .background { Fondo() }
        .sheet(isPresented: $muestraOpciones) { OpcionesView() }
    }

    private var barraCentral: some View {
        HStack {
            Button { modelo.deshacer() } label: {
                Image(systemName: "arrow.uturn.backward")
                    .frame(width: 46, height: 34)
                    .cristal(en: Capsule())
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Deshacer la última jugada")

            Spacer(minLength: 0)
            if estado.tocaCambiarDeLado {
                Text("Cambio de lado")
                    .font(.caption2.bold())
                    .foregroundStyle(Color.pelota)
                    .multilineTextAlignment(.center)
            } else {
                Text(estado.canto)
                    .font(.headline.monospacedDigit())
                    .accessibilityLabel("Marcador: \(estado.canto)")
            }
            Spacer(minLength: 0)

            Button { muestraOpciones = true } label: {
                Image(systemName: "ellipsis")
                    .frame(width: 46, height: 34)
                    .cristal(en: Capsule())
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Opciones del partido")
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 4)
    }
}

private struct ZonaEquipo: View {
    let equipo: Equipo
    let estado: Estado

    @Environment(Modelo.self) private var modelo
    @Environment(\.accessibilityReduceMotion) private var reduceMovimiento

    private var saca: Bool { estado.saca == equipo }
    private let forma = RoundedRectangle(cornerRadius: 26, style: .continuous)

    private var detalleDeSaque: String {
        let numero = estado.configuracion.usaNumeroDeSaque ? "Saque \(estado.numeroDeSaque)" : "Saca"
        return "\(numero), \(estado.ladoDeSaque.nombre)"
    }

    /// Un círculo por cada juego necesario para ganar, relleno si ya es suyo.
    private var juegosGanados: some View {
        HStack(spacing: 3) {
            ForEach(0..<estado.configuracion.juegosParaGanar, id: \.self) { numero in
                Image(systemName: numero < estado.juegosGanados[equipo] ? "circle.fill" : "circle")
            }
        }
        .font(.system(size: 9))
    }

    private var descripcion: String {
        var partes = ["\(equipo.nombre), \(estado.puntos[equipo]) puntos"]
        if saca { partes.append(detalleDeSaque) }
        if estado.configuracion.juegos > 1 {
            partes.append("juegos ganados: \(estado.juegosGanados[equipo])")
        }
        return partes.joined(separator: ", ")
    }

    var body: some View {
        Button { modelo.anotar(ganaJugada: equipo) } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(equipo.nombre).font(.headline)
                        if estado.configuracion.juegos > 1 { juegosGanados }
                    }
                    if saca {
                        Text(detalleDeSaque)
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(Color.pelota)
                    }
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                Spacer(minLength: 4)
                Text("\(estado.puntos[equipo])")
                    .font(.system(size: 60, weight: .bold, design: .rounded).monospacedDigit())
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .contentTransition(.numericText())
                    .animation(reduceMovimiento ? nil : .snappy, value: estado.puntos[equipo])
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .cristal(equipo.color, en: forma)
            .overlay {
                if saca { forma.strokeBorder(Color.pelota, lineWidth: 2) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(descripcion)
        .accessibilityHint("Anota que han ganado la jugada")
    }
}

private struct OpcionesView: View {
    @Environment(Modelo.self) private var modelo
    @Environment(\.dismiss) private var cerrar
    @State private var confirmaAbandono = false

    var body: some View {
        @Bindable var modelo = modelo

        List {
            Toggle("Cantar el marcador", isOn: $modelo.vozActiva)
            Button("Abandonar partido", role: .destructive) { confirmaAbandono = true }
        }
        .confirmationDialog("¿Abandonar el partido?", isPresented: $confirmaAbandono) {
            Button("Abandonar partido", role: .destructive) {
                cerrar()
                Task { await modelo.abandonar() }
            }
            Button("Seguir jugando", role: .cancel) {}
        } message: {
            Text("El marcador no se guardará en el historial.")
        }
    }
}
