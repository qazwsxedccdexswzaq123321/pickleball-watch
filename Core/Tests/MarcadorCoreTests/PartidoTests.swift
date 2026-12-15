import Foundation
import XCTest
@testable import MarcadorCore

final class PartidoTests: XCTestCase {
    private func partido(
        _ configuracion: Configuracion = Configuracion(),
        _ jugadas: [Equipo] = []
    ) -> Partido {
        var partido = Partido(configuracion: configuracion)
        for equipo in jugadas { partido.anotar(ganaJugada: equipo) }
        return partido
    }

    private func veces(_ equipo: Equipo, _ numero: Int) -> [Equipo] {
        Array(repeating: equipo, count: numero)
    }

    func testDoblesEmpiezaEnCeroCeroDos() {
        XCTAssertEqual(partido().estado.canto, "0-0-2")
    }

    func testElPrimerFalloDelPartidoEsCambioDeSaque() {
        let estado = partido(Configuracion(), [.ellos]).estado
        XCTAssertEqual(estado.ultimoSuceso, .cambioDeSaque)
        XCTAssertEqual(estado.saca, .ellos)
        XCTAssertEqual(estado.canto, "0-0-1")
    }

    func testEnDoblesHaySegundoSaqueAntesDelCambio() {
        let segundo = partido(Configuracion(), [.ellos, .nosotros]).estado
        XCTAssertEqual(segundo.ultimoSuceso, .segundoSaque)
        XCTAssertEqual(segundo.saca, .ellos)
        XCTAssertEqual(segundo.canto, "0-0-2")
        XCTAssertEqual(segundo.ladoDeSaque, .izquierda)

        let cambio = partido(Configuracion(), [.ellos, .nosotros, .nosotros]).estado
        XCTAssertEqual(cambio.saca, .nosotros)
        XCTAssertEqual(cambio.canto, "0-0-1")
        XCTAssertEqual(cambio.ladoDeSaque, .derecha)
    }

    func testSoloPuntuaQuienSaca() {
        let estado = partido(Configuracion(), [.nosotros, .nosotros, .ellos]).estado
        XCTAssertEqual(estado.puntos, Marcador(nosotros: 2, ellos: 0))
        XCTAssertEqual(estado.canto, "0-2-1")
    }

    func testQuienSacaCambiaDeLadoConCadaPunto() {
        XCTAssertEqual(partido().estado.ladoDeSaque, .derecha)
        XCTAssertEqual(partido(Configuracion(), [.nosotros]).estado.ladoDeSaque, .izquierda)
        XCTAssertEqual(partido(Configuracion(), veces(.nosotros, 2)).estado.ladoDeSaque, .derecha)
    }

    func testIndividualSeSacaSegunLosPuntosPropios() {
        let individual = Configuracion(modalidad: .individual)
        let estado = partido(individual, [.nosotros, .ellos, .nosotros]).estado
        XCTAssertEqual(estado.canto, "1-0")
        XCTAssertEqual(estado.saca, .nosotros)
        XCTAssertEqual(estado.ladoDeSaque, .izquierda)
    }

    func testHayQueGanarPorDos() {
        let individual = Configuracion(modalidad: .individual)
        let empate = veces(.nosotros, 10) + veces(.ellos, 11)
        let aUno = partido(individual, empate + [.ellos]).estado
        XCTAssertEqual(aUno.puntos, Marcador(nosotros: 10, ellos: 11))
        XCTAssertNil(aUno.ganador)

        let terminado = partido(individual, empate + [.ellos, .ellos]).estado
        XCTAssertEqual(terminado.ganador, .ellos)
        XCTAssertEqual(terminado.ultimoSuceso, .finDePartido(.ellos, Marcador(nosotros: 10, ellos: 12)))
    }

    func testCambioDeLadoUnaSolaVezEnElJuegoDecisivo() {
        XCTAssertFalse(partido(Configuracion(), veces(.nosotros, 5)).estado.tocaCambiarDeLado)
        XCTAssertTrue(partido(Configuracion(), veces(.nosotros, 6)).estado.tocaCambiarDeLado)
        XCTAssertFalse(partido(Configuracion(), veces(.nosotros, 7)).estado.tocaCambiarDeLado)
        XCTAssertEqual(Configuracion(puntosParaGanar: 15).puntosParaCambiarDeLado, 8)
        XCTAssertEqual(Configuracion(puntosParaGanar: 21).puntosParaCambiarDeLado, 11)
    }

    func testAlMejorDeTres() {
        let config = Configuracion(juegos: 3)
        XCTAssertFalse(partido(config, veces(.nosotros, 6)).estado.tocaCambiarDeLado)

        let primero = partido(config, veces(.nosotros, 11)).estado
        XCTAssertEqual(primero.juegosGanados, Marcador(nosotros: 1, ellos: 0))
        XCTAssertNil(primero.ganador)
        XCTAssertTrue(primero.tocaCambiarDeLado)
        XCTAssertEqual(primero.saca, .ellos)
        XCTAssertEqual(primero.canto, "0-0-2")

        let empate = veces(.nosotros, 11) + veces(.ellos, 11)
        XCTAssertEqual(partido(config, empate).estado.saca, .nosotros)
        XCTAssertTrue(partido(config, empate + veces(.nosotros, 6)).estado.tocaCambiarDeLado)
        XCTAssertEqual(partido(config, empate + veces(.nosotros, 11)).estado.ganador, .nosotros)
    }

    func testRallyPuntuaTambienQuienResta() {
        let estado = partido(Configuracion(sistema: .rally), [.ellos]).estado
        XCTAssertEqual(estado.puntos, Marcador(nosotros: 0, ellos: 1))
        XCTAssertEqual(estado.saca, .ellos)
        XCTAssertEqual(estado.canto, "1-0")
        XCTAssertEqual(estado.ladoDeSaque, .izquierda)
    }

    func testRallySePuedeGanarRestando() {
        let jugadas = veces(.ellos, 9) + veces(.nosotros, 9) + [.ellos, .ellos]
        let estado = partido(Configuracion(sistema: .rally), jugadas).estado
        XCTAssertEqual(estado.ganador, .ellos)

        let restando = veces(.ellos, 10) + [.nosotros, .ellos]
        XCTAssertEqual(partido(Configuracion(sistema: .rally), restando).estado.ganador, .ellos)
    }

    func testDeshacerTambienTrasElUltimoPunto() {
        var actual = partido(Configuracion(), veces(.nosotros, 10))
        let antes = actual
        actual.anotar(ganaJugada: .nosotros)
        XCTAssertEqual(actual.estado.ganador, .nosotros)
        actual.deshacer()
        XCTAssertEqual(actual, antes)
        XCTAssertNil(actual.estado.ganador)
    }

    func testDeshacerSinJugadasNoHaceNada() {
        var actual = partido()
        actual.deshacer()
        XCTAssertEqual(actual, partido())
    }

    func testTrasElFinalNoSeAnotaMas() {
        let terminado = partido(Configuracion(), veces(.nosotros, 11))
        var otro = terminado
        otro.anotar(ganaJugada: .ellos)
        XCTAssertEqual(otro, terminado)
    }

    func testSeGuardaYSeRecupera() throws {
        let original = partido(Configuracion(juegos: 3), [.nosotros, .ellos, .ellos])
        let datos = try JSONEncoder().encode(original)
        XCTAssertEqual(try JSONDecoder().decode(Partido.self, from: datos), original)
    }

    func testAnuncios() {
        XCTAssertEqual(partido().estado.anuncio, "0, 0, 2.")
        XCTAssertEqual(partido(Configuracion(), [.ellos]).estado.anuncio, "Cambio de saque. 0, 0, 1.")
        XCTAssertEqual(
            partido(Configuracion(), veces(.nosotros, 6)).estado.anuncio,
            "Cambio de lado. 6, 0, 2."
        )
        XCTAssertEqual(
            partido(Configuracion(), veces(.nosotros, 11)).estado.anuncio,
            "Partido para nosotros, 11 a 0."
        )
    }
}
