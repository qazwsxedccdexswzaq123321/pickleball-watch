public enum Equipo: String, Codable, Sendable, CaseIterable {
    case nosotros, ellos

    public var rival: Equipo { self == .nosotros ? .ellos : .nosotros }
}

public enum Modalidad: String, Codable, Sendable, CaseIterable {
    case individual, dobles
}

public enum Sistema: String, Codable, Sendable, CaseIterable {
    /// Tradicional: solo puntúa el equipo que saca.
    case cambioDeSaque
    /// Rally scoring: hay punto en cada jugada.
    case rally
}

public enum Lado: String, Codable, Sendable {
    case derecha, izquierda

    var opuesto: Lado { self == .derecha ? .izquierda : .derecha }
}

public struct Configuracion: Codable, Equatable, Sendable {
    public var modalidad: Modalidad
    public var sistema: Sistema
    /// 11, 15 o 21. Siempre hay que ganar por 2.
    public var puntosParaGanar: Int
    /// 1 (partido a un juego) o 3 (al mejor de tres).
    public var juegos: Int
    public var primerSaque: Equipo

    public init(
        modalidad: Modalidad = .dobles,
        sistema: Sistema = .cambioDeSaque,
        puntosParaGanar: Int = 11,
        juegos: Int = 1,
        primerSaque: Equipo = .nosotros
    ) {
        self.modalidad = modalidad
        self.sistema = sistema
        self.puntosParaGanar = puntosParaGanar
        self.juegos = juegos
        self.primerSaque = primerSaque
    }

    public var juegosParaGanar: Int { juegos / 2 + 1 }

    /// En el juego decisivo se cambia de lado a los 6, 8 u 11 puntos.
    public var puntosParaCambiarDeLado: Int { (puntosParaGanar + 1) / 2 }

    /// Solo en dobles con puntuación tradicional hay primer y segundo saque.
    public var usaNumeroDeSaque: Bool {
        modalidad == .dobles && sistema == .cambioDeSaque
    }
}
