import XCTest
import Foundation
@testable import Vinilo

/// Pruebas de la cola: es la lógica que más fácil se rompe al tocar la app.
final class PlaybackQueueTests: XCTestCase {

    // MARK: - Utilidades

    private func makeTracks(_ count: Int) -> [Track] {
        (0..<count).map { index in
            Track(
                id: "pista-\(index).mp3",
                url: URL(fileURLWithPath: "/tmp/pista-\(index).mp3"),
                title: "Pista \(index)",
                artist: "Artista",
                album: "Álbum",
                duration: 120,
                artwork: nil,
                fileSize: 1_000
            )
        }
    }

    // MARK: - Carga

    func testCargaEmpiezaEnLaCancionPedida() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(3), startAt: 2)

        XCTAssertEqual(queue.currentTrack?.title, "Pista 2")
    }

    func testIndiceFueraDeRangoEmpiezaEnLaPrimera() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(3), startAt: 99)

        XCTAssertEqual(queue.currentTrack?.title, "Pista 0")
    }

    func testColaVaciaNoTieneCancion() {
        var queue = PlaybackQueue()
        queue.setTracks([], startAt: 0)

        XCTAssertTrue(queue.isEmpty)
        XCTAssertNil(queue.currentTrack)
    }

    // MARK: - Avanzar y retroceder

    func testSiguienteAvanza() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(3), startAt: 0)

        XCTAssertEqual(queue.next()?.title, "Pista 1")
        XCTAssertEqual(queue.next()?.title, "Pista 2")
    }

    func testSiguienteAlFinalSinRepetirDevuelveNil() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(2), startAt: 1)

        XCTAssertNil(queue.next())
    }

    func testRepetirTodoVuelveAlPrincipio() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(2), startAt: 1)
        queue.repeatMode = .all

        XCTAssertEqual(queue.next()?.title, "Pista 0")
    }

    func testRepetirUnaSoloAlTerminarSola() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(2), startAt: 0)
        queue.repeatMode = .one

        // Al terminar sola, repite la misma.
        XCTAssertEqual(queue.next(automatic: true)?.title, "Pista 0")
        // Al pulsar "siguiente" a mano, avanza.
        XCTAssertEqual(queue.next(automatic: false)?.title, "Pista 1")
    }

    func testAnteriorAlPrincipioSeQuedaEnLaPrimera() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(3), startAt: 0)

        XCTAssertEqual(queue.previous()?.title, "Pista 0")
    }

    func testAnteriorConRepetirTodoVaAlFinal() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(3), startAt: 0)
        queue.repeatMode = .all

        XCTAssertEqual(queue.previous()?.title, "Pista 2")
    }

    // MARK: - Salto directo

    func testSaltoDirectoACancionConcreta() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(4), startAt: 0)

        XCTAssertEqual(queue.jump(toTrackAt: 3)?.title, "Pista 3")
        XCTAssertEqual(queue.currentTrack?.title, "Pista 3")
    }

    // MARK: - Aleatorio

    func testAleatorioConservaLaCancionActualYNoPierdeNinguna() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(5), startAt: 3)

        queue.toggleShuffle()

        XCTAssertTrue(queue.shuffleEnabled)
        // La canción que suena no cambia al activar el aleatorio.
        XCTAssertEqual(queue.currentTrack?.title, "Pista 3")
        // El orden sigue siendo una permutación completa de la biblioteca.
        XCTAssertEqual(queue.order.count, 5)
        XCTAssertEqual(Set(queue.order), Set(0..<5))
    }

    func testDesactivarAleatorioVuelveAlOrdenOriginal() {
        var queue = PlaybackQueue()
        queue.setTracks(makeTracks(5), startAt: 2)

        queue.toggleShuffle()
        queue.toggleShuffle()

        XCTAssertFalse(queue.shuffleEnabled)
        XCTAssertEqual(queue.order, Array(0..<5))
        XCTAssertEqual(queue.currentTrack?.title, "Pista 2")
    }

    func testAleatorioConCancionElegidaLaPonePrimero() {
        var queue = PlaybackQueue()
        // Activa el aleatorio antes de cargar la lista.
        queue.toggleShuffle()
        queue.setTracks(makeTracks(6), startAt: 4)

        XCTAssertEqual(queue.currentTrack?.title, "Pista 4")
        XCTAssertEqual(queue.order.first, 4)
        XCTAssertEqual(Set(queue.order), Set(0..<6))
    }

    // MARK: - Repetición

    func testModoDeRepeticionCicla() {
        XCTAssertEqual(RepeatMode.off.next, .all)
        XCTAssertEqual(RepeatMode.all.next, .one)
        XCTAssertEqual(RepeatMode.one.next, .off)
        XCTAssertFalse(RepeatMode.off.isEnabled)
        XCTAssertTrue(RepeatMode.one.isEnabled)
    }
}
