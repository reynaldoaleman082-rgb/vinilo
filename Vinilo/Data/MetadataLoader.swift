import AVFoundation
import UIKit

/// Metadatos extraídos de un archivo de audio.
/// Se guarda en la caché, por eso es `Codable`.
struct AudioMetadata: Codable, Sendable {
    var title: String
    var artist: String
    var album: String
    var duration: Double
    var artwork: Data?
}

/// Lee los metadatos de un archivo con AVFoundation.
enum MetadataLoader {
    /// Devuelve título, artista, álbum, duración y carátula.
    /// Si una etiqueta falta, usa un valor razonable en lugar de fallar.
    static func load(url: URL) async -> AudioMetadata {
        let asset = AVURLAsset(url: url)
        var metadata = AudioMetadata(
            title: url.deletingPathExtension().lastPathComponent,
            artist: "",
            album: "",
            duration: 0,
            artwork: nil
        )

        if let duration = try? await asset.load(.duration) {
            let seconds = CMTimeGetSeconds(duration)
            if seconds.isFinite, seconds > 0 {
                metadata.duration = seconds
            }
        }

        if let items = try? await asset.load(.commonMetadata) {
            for item in items {
                guard let key = item.commonKey else { continue }

                switch key {
                case .commonKeyTitle:
                    if let value = try? await item.load(.stringValue), !value.isEmpty {
                        metadata.title = value
                    }
                case .commonKeyArtist, .commonKeyAuthor:
                    if let value = try? await item.load(.stringValue),
                       !value.isEmpty,
                       metadata.artist.isEmpty {
                        metadata.artist = value
                    }
                case .commonKeyAlbumName:
                    if let value = try? await item.load(.stringValue), !value.isEmpty {
                        metadata.album = value
                    }
                case .commonKeyArtwork:
                    if let data = try? await item.load(.dataValue) {
                        metadata.artwork = downsample(data)
                    }
                default:
                    break
                }
            }
        }

        return metadata
    }

    /// Reduce la carátula para que la caché en disco no crezca de más.
    private static func downsample(_ data: Data, maxPixel: CGFloat = 600) -> Data? {
        guard let image = UIImage(data: data) else { return nil }

        let longestSide = max(image.size.width, image.size.height)
        guard longestSide > maxPixel else {
            return image.jpegData(compressionQuality: 0.85) ?? data
        }

        let scale = maxPixel / longestSide
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: size)
        let scaled = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: size))
        }
        return scaled.jpegData(compressionQuality: 0.85)
    }
}
