import SwiftUI
import XCTest
@testable import Vinilo

/// Renderiza el reproductor con una pista de prueba para revisar el layout en CI.
/// No comprueba píxeles: solo genera imágenes que se suben como artefacto.
@MainActor
final class PlayerSnapshotTests: XCTestCase {
    func testRenderPlayer() throws {
        try render(dynamicTypeSize: .large, name: "player-snapshot.png")
    }

    func testRenderPlayerAccessibility() throws {
        try render(
            dynamicTypeSize: .accessibility3,
            name: "player-snapshot-large.png",
            allowsScroll: false
        )
    }

    /// Nombre largo: comprueba que el título se corta con "..." en una línea.
    func testRenderPlayerLongTitle() throws {
        try render(
            dynamicTypeSize: .large,
            name: "player-snapshot-longtitle.png",
            title: "MIL VIDAS (Versión Deluxe Remasterizada En Directo Desde Madrid)"
        )
    }

    private func render(
        dynamicTypeSize: DynamicTypeSize,
        name: String,
        allowsScroll: Bool = true,
        title: String = "MIL VIDAS"
    ) throws {
        let wav = try makeSilentWav()
        let track = Track(
            id: "snapshot",
            url: wav,
            title: title,
            artist: "Gabriel Armando Mora Quintero, Bryan David Castro Sosa, K",
            album: "LO MISMO DE SIEMPRE",
            duration: 3,
            artwork: nil,
            fileSize: 0
        )

        let store = PlayerStore()
        store.play(tracks: [track], startAt: 0)
        // Un tercio de progreso para que el relleno de la barra sea visible.
        store.seek(to: 1)

        // Fondo negro y esquema oscuro, igual que en la app real: sin esto
        // `Color.primary` sale negro y el texto o los iconos se pierden.
        let player = ZStack {
            Color.black
            PlayerContent(onClose: {}, allowsScroll: allowsScroll)
        }
        .environment(store)
        .environment(\.colorScheme, .dark)
        .dynamicTypeSize(dynamicTypeSize)
        .frame(width: 393, height: 852)

        let renderer = ImageRenderer(content: player)
        renderer.scale = 2
        let image = try XCTUnwrap(renderer.uiImage)
        let data = try XCTUnwrap(image.pngData())

        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        try data.write(to: documents.appendingPathComponent(name))
    }

    /// WAV de 3 segundos de silencio: permite que `AVAudioPlayer` cargue la
    /// pista y la barra muestre progreso real en el snapshot.
    private func makeSilentWav() throws -> URL {
        let sampleRate: UInt32 = 8000
        let channels: UInt16 = 1
        let bits: UInt16 = 16
        let seconds: UInt32 = 3
        let dataSize = seconds * sampleRate * UInt32(channels) * UInt32(bits / 8)

        var data = Data()
        func text(_ value: String) { data.append(contentsOf: Array(value.utf8)) }
        func u32(_ value: UInt32) {
            var little = value.littleEndian
            withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
        }
        func u16(_ value: UInt16) {
            var little = value.littleEndian
            withUnsafeBytes(of: &little) { data.append(contentsOf: $0) }
        }

        text("RIFF")
        u32(36 + dataSize)
        text("WAVE")
        text("fmt ")
        u32(16)
        u16(1)
        u16(channels)
        u32(sampleRate)
        u32(sampleRate * UInt32(channels) * UInt32(bits / 8))
        u16(channels * bits / 8)
        u16(bits)
        text("data")
        u32(dataSize)
        data.append(Data(repeating: 0, count: Int(dataSize)))

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("vinilo-silencio.wav")
        try data.write(to: url)
        return url
    }
}
