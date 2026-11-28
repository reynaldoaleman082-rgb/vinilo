import Foundation

/// Implementación real sobre la carpeta Documents de la app.
///
/// Es un `actor` para que el escaneo y la lectura de metadatos ocurran fuera
/// del hilo principal y la interfaz no se congele con bibliotecas grandes.
actor FileTrackRepository: TrackRepository {
    private let fileManager = FileManager.default
    private let documentsURL: URL
    private let cacheURL: URL

    /// Formatos que AVFoundation reproduce en iOS.
    private static let audioExtensions: Set<String> = [
        "mp3", "m4a", "m4b", "aac", "alac", "wav", "aif", "aiff", "flac", "caf"
    ]

    init() {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        documentsURL = documents

        let support = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Vinilo", isDirectory: true)
        try? FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        cacheURL = support.appendingPathComponent("metadata-cache.json")
    }

    // MARK: - Caché de metadatos

    /// Entrada de caché: si el archivo no cambió de tamaño ni de fecha,
    /// se reutilizan sus metadatos y no se vuelve a abrir el audio.
    private struct CacheEntry: Codable {
        var size: Int64
        var modified: Date
        var metadata: AudioMetadata
    }

    private func loadCache() -> [String: CacheEntry] {
        guard let data = try? Data(contentsOf: cacheURL),
              let decoded = try? JSONDecoder().decode([String: CacheEntry].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func saveCache(_ cache: [String: CacheEntry]) {
        guard let data = try? JSONEncoder().encode(cache) else { return }
        try? data.write(to: cacheURL, options: .atomic)
    }

    // MARK: - TrackRepository

    func loadTracks() async throws -> [Track] {
        var cache = loadCache()
        var result: [Track] = []
        var usedKeys = Set<String>()

        let keys: [URLResourceKey] = [.fileSizeKey, .contentModificationDateKey, .isRegularFileKey]

        for fileURL in audioFileURLs() {
            guard let values = try? fileURL.resourceValues(forKeys: Set(keys)),
                  values.isRegularFile == true else { continue }

            let key = relativePath(for: fileURL)
            let size = Int64(values.fileSize ?? 0)
            let modified = values.contentModificationDate ?? .distantPast
            usedKeys.insert(key)

            let metadata: AudioMetadata
            if let cached = cache[key], cached.size == size, cached.modified == modified {
                metadata = cached.metadata
            } else {
                metadata = await MetadataLoader.load(url: fileURL)
                cache[key] = CacheEntry(size: size, modified: modified, metadata: metadata)
            }

            result.append(
                Track(
                    id: key,
                    url: fileURL,
                    title: metadata.title.isEmpty
                        ? fileURL.deletingPathExtension().lastPathComponent
                        : metadata.title,
                    artist: metadata.artist,
                    album: metadata.album,
                    duration: metadata.duration,
                    artwork: metadata.artwork,
                    fileSize: size
                )
            )
        }

        // Descarta entradas de archivos que ya no existen.
        cache = cache.filter { usedKeys.contains($0.key) }
        saveCache(cache)

        return result.sorted {
            $0.title.localizedStandardCompare($1.title) == .orderedAscending
        }
    }

    func importFile(from url: URL) async throws -> URL {
        let destination = uniqueDestination(for: url.lastPathComponent)
        try fileManager.copyItem(at: url, to: destination)
        return destination
    }

    func delete(_ track: Track) async throws {
        try fileManager.removeItem(at: track.url)
    }

    // MARK: - Utilidades

    /// Lista los archivos de audio de Documents.
    ///
    /// Es síncrona a propósito: recorrer un `NSEnumerator` dentro de una
    /// función `async` da error en el modo de lenguaje de Swift 6.
    private func audioFileURLs() -> [URL] {
        let keys: [URLResourceKey] = [.fileSizeKey, .contentModificationDateKey, .isRegularFileKey]
        guard let enumerator = fileManager.enumerator(
            at: documentsURL,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles]
        ) else {
            return []
        }

        var urls: [URL] = []
        for case let fileURL as URL in enumerator
        where Self.audioExtensions.contains(fileURL.pathExtension.lowercased()) {
            urls.append(fileURL)
        }
        return urls
    }

    /// Ruta relativa a Documents; si algo falla, devuelve solo el nombre.
    private func relativePath(for url: URL) -> String {
        let base = documentsURL.path
        guard url.path.hasPrefix(base) else { return url.lastPathComponent }
        let suffix = String(url.path.dropFirst(base.count))
        return suffix.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    /// Evita sobrescribir: si existe `tema.mp3`, usa `tema (2).mp3`.
    private func uniqueDestination(for fileName: String) -> URL {
        let base = (fileName as NSString).deletingPathExtension
        let ext = (fileName as NSString).pathExtension
        var candidate = documentsURL.appendingPathComponent(fileName)
        var counter = 2

        while fileManager.fileExists(atPath: candidate.path) {
            let name = ext.isEmpty ? "\(base) (\(counter))" : "\(base) (\(counter)).\(ext)"
            candidate = documentsURL.appendingPathComponent(name)
            counter += 1
        }

        return candidate
    }
}
