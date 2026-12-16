import MarcadorCore
import SwiftUI

struct InicioView: View {
    @Environment(Modelo.self) private var modelo

    var body: some View {
        @Bindable var modelo = modelo

        NavigationStack {
            List {
                Button {
                    Task { await modelo.empezar() }
                } label: {
                    // Con Label, el icono se alinea con la primera línea y no con el centro.
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill").accessibilityHidden(true)
                        Text("Empezar partido")
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .buttonStyle(BotonCristal(principal: true))
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())

                Section("Partido") {
                    Picker("Modalidad", selection: $modelo.configuracion.modalidad) {
                        ForEach(Modalidad.allCases, id: \.self) { Text($0.nombre).tag($0) }
                    }
                    Picker("Saca primero", selection: $modelo.configuracion.primerSaque) {
                        ForEach(Equipo.allCases, id: \.self) { Text($0.nombre).tag($0) }
                    }
                    Picker("Puntos", selection: $modelo.configuracion.puntosParaGanar) {
                        ForEach([11, 15, 21], id: \.self) { Text("A \($0)").tag($0) }
                    }
                    Picker("Juegos", selection: $modelo.configuracion.juegos) {
                        Text("A un juego").tag(1)
                        Text("Al mejor de 3").tag(3)
                    }
                    Picker("Puntúa", selection: $modelo.configuracion.sistema) {
                        ForEach(Sistema.allCases, id: \.self) { Text($0.nombre).tag($0) }
                    }
                }

                Section {
                    Toggle("Cantar el marcador", isOn: $modelo.vozActiva)
                    NavigationLink("Historial") { HistorialView() }
                    NavigationLink("Privacidad") { PrivacidadView() }
                }
            }
            .tint(.pelota)
            .containerBackground(for: .navigation) { Fondo() }
            .navigationTitle { Text("Pickleball").foregroundStyle(Color.pelota) }
        }
    }
}
