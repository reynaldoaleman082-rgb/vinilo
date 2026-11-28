import Foundation

/// Puerto de acceso a la biblioteca de archivos.
///
/// El dominio y los stores dependen de esta interfaz, no de `FileManager`,
/// así que se pueden sustituir por una implementación falsa en tests.
protocol TrackRepository {
    func loadTracks() async throws -> [Track]
    func importFile(from url: URL) async throws -> URL
    func delete(_ track: Track) async throws
}
