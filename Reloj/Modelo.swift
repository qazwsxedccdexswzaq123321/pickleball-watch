import Foundation
import MarcadorCore
import Observation

struct PartidoGuardado: Codable, Identifiable {
    let id: UUID
    let fecha: Date
    let partido: Partido
}

/// Une las reglas con las pantallas, la voz, la vibración y Salud.
@MainActor
@Observable
final class Modelo {
    private(set) var partido: Partido?
    private(set) var historial: [PartidoGuardado]

    var configuracion: Configuracion {
        didSet { Almacen.guardar(configuracion, en: .configuracion) }
    }
    var vozActiva: Bool {
        didSet {
            UserDefaults.standard.set(vozActiva, forKey: "vozActiva")
            if !vozActiva { voz.callar() }
        }
    }

    @ObservationIgnored private let voz = Voz()
    @ObservationIgnored private let entrenamiento = Entrenamiento()
    @ObservationIgnored private var ultimoToque = Date.distantPast

    init() {
        partido = Almacen.leer(Partido.self, de: .partidoEnCurso)
        historial = Almacen.leer([PartidoGuardado].self, de: .historial) ?? []
        configuracion = Almacen.leer(Configuracion.self, de: .configuracion) ?? Configuracion()
        vozActiva = UserDefaults.standard.object(forKey: "vozActiva") as? Bool ?? true
    }

    func empezar() async {
        let nuevo = Partido(configuracion: configuracion)
        cambiar(a: nuevo)
        hablar(nuevo.estado)
        await entrenamiento.empezar()
    }

    /// Si la app se cerró a mitad de partido, sigue donde estaba.
    func reanudarSiHaceFalta() async {
        guard partido != nil else { return }
        await entrenamiento.empezar()
    }

    func anotar(ganaJugada equipo: Equipo) {
        // Dos toques casi seguidos son un toque involuntario.
        guard var actual = partido, Date.now.timeIntervalSince(ultimoToque) > 0.7 else { return }
        ultimoToque = .now
        actual.anotar(ganaJugada: equipo)
        cambiar(a: actual)

        let estado = actual.estado
        Vibracion.avisar(de: estado)
        hablar(estado)
    }

    func deshacer() {
        guard var actual = partido, !actual.jugadas.isEmpty else { return }
        actual.deshacer()
        cambiar(a: actual)
        voz.callar()
        Vibracion.deshacer()
    }

    func guardarYTerminar() async {
        guard let actual = partido else { return }
        historial.insert(PartidoGuardado(id: UUID(), fecha: .now, partido: actual), at: 0)
        Almacen.guardar(historial, en: .historial)
        cambiar(a: nil)
        await entrenamiento.terminar()
    }

    /// Descarta el marcador, pero conserva el entrenamiento en Salud.
    func abandonar() async {
        cambiar(a: nil)
        voz.callar()
        await entrenamiento.terminar()
    }

    func borrarDelHistorial(_ posiciones: IndexSet) {
        for posicion in posiciones.sorted(by: >) { historial.remove(at: posicion) }
        Almacen.guardar(historial, en: .historial)
    }

    private func cambiar(a nuevo: Partido?) {
        partido = nuevo
        if let nuevo {
            Almacen.guardar(nuevo, en: .partidoEnCurso)
        } else {
            Almacen.borrar(.partidoEnCurso)
        }
    }

    private func hablar(_ estado: Estado) {
        if vozActiva { voz.decir(estado.anuncio) }
    }
}
