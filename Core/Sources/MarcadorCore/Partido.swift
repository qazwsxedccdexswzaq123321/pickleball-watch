/// Un partido es su configuración y la lista de jugadas, nada más.
/// El marcador se calcula repasando las jugadas, así que deshacer
/// es quitar la última y nunca puede dejar el marcador incoherente.
public struct Partido: Codable, Equatable, Sendable {
    public let configuracion: Configuracion
    public private(set) var jugadas: [Equipo] = []

    public init(configuracion: Configuracion) {
        self.configuracion = configuracion
    }

    public var estado: Estado {
        var estado = Estado(configuracion: configuracion)
        for equipo in jugadas { estado.aplicar(ganaJugada: equipo) }
        return estado
    }

    public mutating func anotar(ganaJugada equipo: Equipo) {
        guard estado.ganador == nil else { return }
        jugadas.append(equipo)
    }

    public mutating func deshacer() {
        _ = jugadas.popLast()
    }
}
