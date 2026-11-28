import Foundation

/// Modo de repetición de la cola.
enum RepeatMode: String, CaseIterable, Sendable {
    case off
    case all
    case one

    /// Icono de SF Symbols para el botón.
    var symbolName: String {
        switch self {
        case .off, .all: return "repeat"
        case .one: return "repeat.1"
        }
    }

    var isEnabled: Bool { self != .off }

    /// Siguiente modo al pulsar el botón: desactivado → todo → una → desactivado.
    var next: RepeatMode {
        switch self {
        case .off: return .all
        case .all: return .one
        case .one: return .off
        }
    }
}

/// Cola de reproducción.
///
/// Separa el orden de reproducción (`order`) del orden de la biblioteca
/// (`tracks`), que es lo que permite activar el aleatorio sin perder la lista
/// original. Toda la lógica vive aquí y se prueba con XCTest.
struct PlaybackQueue: Sendable {
    /// Canciones que forman la cola, en el orden de la biblioteca.
    private(set) var tracks: [Track] = []
    /// Permutación de índices sobre `tracks`: el orden real de reproducción.
    private(set) var order: [Int] = []
    /// Posición actual dentro de `order`. -1 significa "nada cargado".
    private(set) var position: Int = -1
    private(set) var shuffleEnabled = false
    var repeatMode: RepeatMode = .off

    var isEmpty: Bool { tracks.isEmpty }

    var currentTrack: Track? {
        guard order.indices.contains(position) else { return nil }
        let index = order[position]
        guard tracks.indices.contains(index) else { return nil }
        return tracks[index]
    }

    // MARK: - Carga

    /// Carga una lista y deja lista la canción indicada.
    /// Con aleatorio activo, la canción elegida suena primero y el resto se mezcla.
    mutating func setTracks(_ newTracks: [Track], startAt index: Int?) {
        tracks = newTracks
        guard !newTracks.isEmpty else {
            order = []
            position = -1
            return
        }

        if shuffleEnabled {
            var indices = Array(newTracks.indices).shuffled()
            if let index, newTracks.indices.contains(index) {
                indices.removeAll { $0 == index }
                indices.insert(index, at: 0)
            }
            order = indices
            position = 0
        } else {
            order = Array(newTracks.indices)
            position = (index.flatMap { newTracks.indices.contains($0) ? $0 : nil }) ?? 0
        }
    }

    /// Vacía la cola.
    mutating func clear() {
        tracks = []
        order = []
        position = -1
    }

    // MARK: - Navegación

    /// Avanza una pista.
    /// - Parameter automatic: `true` cuando la pista terminó sola. Con
    ///   "repetir una" solo se repite en ese caso, no al pulsar "siguiente".
    /// - Returns: la pista nueva, o `nil` si la cola terminó.
    mutating func next(automatic: Bool = false) -> Track? {
        guard !tracks.isEmpty, position >= 0 else { return nil }

        if automatic, repeatMode == .one {
            return currentTrack
        }

        if position + 1 < order.count {
            position += 1
            return currentTrack
        }

        if repeatMode == .all {
            if shuffleEnabled {
                order.shuffle()
            }
            position = 0
            return currentTrack
        }

        return nil
    }

    /// Retrocede una pista. Al principio de la lista vuelve al final si
    /// "repetir todo" está activo.
    mutating func previous() -> Track? {
        guard !tracks.isEmpty, position >= 0 else { return nil }

        if position > 0 {
            position -= 1
            return currentTrack
        }

        if repeatMode == .all {
            position = order.count - 1
            return currentTrack
        }

        return currentTrack
    }

    /// Salta a una canción concreta de la biblioteca.
    mutating func jump(toTrackAt index: Int) -> Track? {
        guard let newPosition = order.firstIndex(of: index) else { return nil }
        position = newPosition
        return currentTrack
    }

    // MARK: - Aleatorio

    /// Activa o desactiva el aleatorio conservando la canción actual.
    mutating func toggleShuffle() {
        shuffleEnabled.toggle()
        guard !tracks.isEmpty else { return }

        let currentID = currentTrack?.id

        if shuffleEnabled {
            var indices = Array(tracks.indices).shuffled()
            if let currentID,
               let currentIndex = tracks.firstIndex(where: { $0.id == currentID }) {
                indices.removeAll { $0 == currentIndex }
                indices.insert(currentIndex, at: 0)
            }
            order = indices
            position = 0
        } else {
            order = Array(tracks.indices)
            if let currentID,
               let currentIndex = tracks.firstIndex(where: { $0.id == currentID }) {
                position = currentIndex
            } else {
                position = 0
            }
        }
    }
}
