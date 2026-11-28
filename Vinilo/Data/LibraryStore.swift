import Foundation
import Observation

/// Agrupación de canciones por álbum, para la pestaña Álbumes.
struct AlbumGroup: Identifiable, Hashable {
    let id: String
    let title: String
    let artist: String
    let tracks: [Track]
    let artwork: Data?
}

/// Estado de la biblioteca: carga, búsqueda, importación y borrado.
@MainActor
@Observable
final class LibraryStore {
    private(set) var tracks: [Track] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var searchText = ""

    private let repository: TrackRepository

    init(repository: TrackRepository = FileTrackRepository()) {
        self.repository = repository
    }

    /// Canciones que pasan el filtro de búsqueda, en el orden de la biblioteca.
    var filteredTracks: [Track] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return tracks }
        return tracks.filter { track in
            track.title.localizedCaseInsensitiveContains(query)
                || track.artist.localizedCaseInsensitiveContains(query)
                || track.album.localizedCaseInsensitiveContains(query)
        }
    }

    /// Álbumes agrupados y ordenados alfabéticamente.
    var albums: [AlbumGroup] {
        let grouped = Dictionary(grouping: tracks) { "\($0.artist)|\($0.album)" }
        return grouped
            .map { key, value in
                AlbumGroup(
                    id: key,
                    title: value.first?.displayAlbum ?? "Álbum desconocido",
                    artist: value.first?.displayArtist ?? "Artista desconocido",
                    tracks: value.sorted {
                        $0.title.localizedStandardCompare($1.title) == .orderedAscending
                    },
                    artwork: value.first(where: { $0.artwork != nil })?.artwork
                )
            }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    var totalSize: Int64 {
        tracks.reduce(0) { $0 + $1.fileSize }
    }

    // MARK: - Acciones

    func reload() async {
        isLoading = true
        defer { isLoading = false }
        do {
            tracks = try await repository.loadTracks()
            errorMessage = nil
        } catch {
            errorMessage = "No se pudo leer la biblioteca: \(error.localizedDescription)"
        }
    }

    /// Importa archivos elegidos en la app Archivos.
    /// Los URLs del selector son de ámbito de seguridad: hay que abrirlos
    /// explícitamente mientras se copian.
    func importFiles(_ urls: [URL]) async {
        isLoading = true
        defer { isLoading = false }

        var failures = 0
        for url in urls {
            let scoped = url.startAccessingSecurityScopedResource()
            defer {
                if scoped { url.stopAccessingSecurityScopedResource() }
            }
            do {
                _ = try await repository.importFile(from: url)
            } catch {
                failures += 1
            }
        }

        if failures > 0 {
            errorMessage = "\(failures) archivo(s) no se pudieron importar."
        }
        await reload()
    }

    func delete(_ track: Track) async {
        do {
            try await repository.delete(track)
            await reload()
        } catch {
            errorMessage = "No se pudo borrar \(track.title)."
        }
    }
}
