import Foundation

/// Una pista de audio local ya leída del disco.
///
/// Es dominio puro: no importa AVFoundation ni SwiftUI, así que se puede
/// probar sin simulador ni dispositivo.
struct Track: Identifiable, Hashable, Sendable {
    /// Ruta relativa dentro de la carpeta Documents. Es estable entre
    /// instalaciones, al contrario que la ruta absoluta del contenedor.
    let id: String
    /// Ruta absoluta en el contenedor de la app.
    let url: URL
    let title: String
    let artist: String
    let album: String
    let duration: TimeInterval
    let artwork: Data?
    let fileSize: Int64

    var displayArtist: String {
        artist.isEmpty ? "Artista desconocido" : artist
    }

    var displayAlbum: String {
        album.isEmpty ? "Álbum desconocido" : album
    }

    /// Duración en formato `m:ss`.
    var formattedDuration: String {
        guard duration.isFinite, duration > 0 else { return "--:--" }
        let total = Int(duration.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
