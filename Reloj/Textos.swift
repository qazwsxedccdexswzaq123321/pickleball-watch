import MarcadorCore

// Textos que ve el usuario. Las reglas no saben nada de ellos.
extension Equipo {
    var nombre: String { self == .nosotros ? "Nosotros" : "Ellos" }
}

extension Modalidad {
    var nombre: String { self == .dobles ? "Dobles" : "Individual" }
}

extension Sistema {
    var nombre: String { self == .cambioDeSaque ? "Solo quien saca" : "En cada jugada" }
}

extension Lado {
    var nombre: String { self == .derecha ? "derecha" : "izquierda" }
}

extension Marcador {
    var texto: String { "\(nosotros)-\(ellos)" }
}
