import SwiftUI

@main
struct MarcadorPickleApp: App {
    @State private var modelo = Modelo()

    var body: some Scene {
        WindowGroup {
            Group {
                if let partido = modelo.partido {
                    if partido.estado.ganador == nil {
                        MarcadorView(estado: partido.estado)
                    } else {
                        FinalView(estado: partido.estado)
                    }
                } else {
                    InicioView()
                }
            }
            .environment(modelo)
            .task { await modelo.reanudarSiHaceFalta() }
        }
    }
}
