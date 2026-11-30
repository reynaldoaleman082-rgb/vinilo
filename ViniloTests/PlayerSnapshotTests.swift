import SwiftUI
import XCTest
@testable import Vinilo

/// Renderiza el reproductor con una pista de prueba para revisar el layout en CI.
/// No comprueba píxeles: solo genera una imagen que se sube como artefacto.
@MainActor
final class PlayerSnapshotTests: XCTestCase {
    func testRenderPlayer() throws {
        let track = Track(
            id: "snapshot",
            url: URL(fileURLWithPath: "/tmp/vinilo-snapshot.mp3"),
            title: "MIL VIDAS",
            artist: "Gabriel Armando Mora Quintero, Bryan David Castro Sosa, K",
            album: "LO MISMO DE SIEMPRE",
            duration: 180,
            artwork: nil,
            fileSize: 0
        )

        let store = PlayerStore()
        store.play(tracks: [track], startAt: 0)

        let player = PlayerContent(onClose: {})
            .environment(store)
            .frame(width: 393, height: 852)

        let renderer = ImageRenderer(content: player)
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.uiImage)
        let data = try XCTUnwrap(image.pngData())

        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let output = documents.appendingPathComponent("player-snapshot.png")
        try data.write(to: output)
    }
}
