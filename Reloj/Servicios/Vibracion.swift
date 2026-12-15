import MarcadorCore
import WatchKit

/// Cada suceso se nota distinto, para no tener que mirar el reloj.
enum Vibracion {
    static func avisar(de estado: Estado) {
        let tipo: WKHapticType
        switch estado.ultimoSuceso {
        case .finDePartido, .finDeJuego: tipo = .success
        case .cambioDeSaque: tipo = .directionDown
        case .segundoSaque: tipo = .click
        case .punto, nil: tipo = estado.tocaCambiarDeLado ? .notification : .directionUp
        }
        WKInterfaceDevice.current().play(tipo)
    }

    static func deshacer() {
        WKInterfaceDevice.current().play(.retry)
    }
}
