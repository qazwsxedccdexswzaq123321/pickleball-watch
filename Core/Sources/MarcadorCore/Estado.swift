public struct Marcador: Codable, Equatable, Sendable {
    public var nosotros = 0
    public var ellos = 0

    public init(nosotros: Int = 0, ellos: Int = 0) {
        self.nosotros = nosotros
        self.ellos = ellos
    }

    public subscript(equipo: Equipo) -> Int {
        get { equipo == .nosotros ? nosotros : ellos }
        set {
            if equipo == .nosotros { nosotros = newValue } else { ellos = newValue }
        }
    }

    public var maximo: Int { max(nosotros, ellos) }
}

/// Lo que ha pasado tras una jugada. La app lo usa para vibrar y hablar.
public enum Suceso: Equatable, Sendable {
    case punto(Equipo)
    case segundoSaque
    case cambioDeSaque
    case finDeJuego(Equipo, Marcador)
    case finDePartido(Equipo, Marcador)
}

public struct Estado: Equatable, Sendable {
    public let configuracion: Configuracion
    public private(set) var puntos = Marcador()
    public private(set) var juegosGanados = Marcador()
    public private(set) var juegosTerminados: [Marcador] = []
    public private(set) var saca: Equipo
    /// 1 o 2. Solo se usa en dobles con puntuación tradicional.
    public private(set) var numeroDeSaque: Int
    /// Lado desde el que se saca, visto por quien saca.
    public private(set) var ladoDeSaque: Lado = .derecha
    public private(set) var ganador: Equipo?
    public private(set) var ultimoSuceso: Suceso?
    /// Verdadero solo justo después de la jugada que obliga a cambiar de lado.
    public private(set) var tocaCambiarDeLado = false

    public init(configuracion: Configuracion) {
        self.configuracion = configuracion
        saca = configuracion.primerSaque
        // El equipo que empieza en dobles solo tiene un saque: por eso 0-0-2.
        numeroDeSaque = configuracion.usaNumeroDeSaque ? 2 : 1
    }

    public var esJuegoDecisivo: Bool {
        juegosTerminados.count == configuracion.juegos - 1
    }

    /// El marcador como se canta: saca - resta - número de saque.
    public var canto: String {
        numerosDelCanto.map(String.init).joined(separator: "-")
    }

    var numerosDelCanto: [Int] {
        let base = [puntos[saca], puntos[saca.rival]]
        return configuracion.usaNumeroDeSaque ? base + [numeroDeSaque] : base
    }

    /// Única entrada del juego: quién ha ganado la jugada.
    public mutating func aplicar(ganaJugada equipo: Equipo) {
        guard ganador == nil else { return }
        tocaCambiarDeLado = false

        if equipo == saca {
            sumarPunto(a: equipo)
        } else if configuracion.sistema == .rally {
            saca = equipo
            sumarPunto(a: equipo)
        } else if configuracion.usaNumeroDeSaque && numeroDeSaque == 1 {
            // Saca el compañero, que está en el otro lado de la pista.
            numeroDeSaque = 2
            ladoDeSaque = ladoDeSaque.opuesto
            ultimoSuceso = .segundoSaque
        } else {
            saca = equipo
            numeroDeSaque = 1
            colocarSaqueTrasCambio()
            ultimoSuceso = .cambioDeSaque
        }
    }

    private mutating func sumarPunto(a equipo: Equipo) {
        let maximoAnterior = puntos.maximo
        puntos[equipo] += 1
        ultimoSuceso = .punto(equipo)

        if configuracion.usaNumeroDeSaque {
            ladoDeSaque = ladoDeSaque.opuesto
        } else {
            ladoDeSaque = ladoSegunPuntos(de: saca)
        }

        if puntos[equipo] >= configuracion.puntosParaGanar,
           puntos[equipo] - puntos[equipo.rival] >= 2 {
            terminarJuego(gana: equipo)
            return
        }

        let limite = configuracion.puntosParaCambiarDeLado
        tocaCambiarDeLado = esJuegoDecisivo
            && maximoAnterior < limite
            && puntos.maximo >= limite
    }

    private mutating func colocarSaqueTrasCambio() {
        // En dobles tradicional siempre empieza quien está a la derecha.
        ladoDeSaque = configuracion.usaNumeroDeSaque ? .derecha : ladoSegunPuntos(de: saca)
    }

    /// Puntos pares, derecha; impares, izquierda.
    private func ladoSegunPuntos(de equipo: Equipo) -> Lado {
        puntos[equipo].isMultiple(of: 2) ? .derecha : .izquierda
    }

    private mutating func terminarJuego(gana equipo: Equipo) {
        let resultado = puntos
        juegosTerminados.append(resultado)
        juegosGanados[equipo] += 1

        if juegosGanados[equipo] == configuracion.juegosParaGanar {
            ganador = equipo
            ultimoSuceso = .finDePartido(equipo, resultado)
            return
        }

        // Juego nuevo: se cambia de lado y empieza sacando el otro equipo.
        puntos = Marcador()
        saca = juegosTerminados.count.isMultiple(of: 2)
            ? configuracion.primerSaque
            : configuracion.primerSaque.rival
        numeroDeSaque = configuracion.usaNumeroDeSaque ? 2 : 1
        ladoDeSaque = .derecha
        tocaCambiarDeLado = true
        ultimoSuceso = .finDeJuego(equipo, resultado)
    }
}
