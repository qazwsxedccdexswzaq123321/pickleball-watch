extension Estado {
    /// Frase que dice la voz después de cada jugada.
    public var anuncio: String {
        let canto = numerosDelCanto.map(String.init).joined(separator: ", ")
        var frases: [String] = []

        switch ultimoSuceso {
        case .finDePartido(let equipo, let marcador):
            return "Partido para \(equipo.rawValue), \(Self.leer(marcador, gana: equipo))."
        case .finDeJuego(let equipo, let marcador):
            frases.append("Juego para \(equipo.rawValue), \(Self.leer(marcador, gana: equipo)).")
        case .cambioDeSaque:
            frases.append("Cambio de saque.")
        case .punto, .segundoSaque, nil:
            break
        }

        if tocaCambiarDeLado { frases.append("Cambio de lado.") }
        frases.append("\(canto).")
        return frases.joined(separator: " ")
    }

    private static func leer(_ marcador: Marcador, gana equipo: Equipo) -> String {
        "\(marcador[equipo]) a \(marcador[equipo.rival])"
    }
}
