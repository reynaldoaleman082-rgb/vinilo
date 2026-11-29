import SwiftUI
import UniformTypeIdentifiers

/// Lista de todas las canciones, con búsqueda e importación.
struct LibraryView: View {
    @Environment(LibraryStore.self) private var library
    @Environment(PlayerStore.self) private var player
    @State private var isImporterPresented = false

    var body: some View {
        @Bindable var library = library

        NavigationStack {
            content
                .navigationTitle("Canciones")
                .searchable(text: $library.searchText, prompt: "Título, artista o álbum")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            isImporterPresented = true
                        } label: {
                            Label("Añadir música", systemImage: "plus")
                        }
                        .accessibilityLabel("Añadir música")
                    }
                }
                .fileImporter(
                    isPresented: $isImporterPresented,
                    allowedContentTypes: [.audio],
                    allowsMultipleSelection: true
                ) { result in
                    switch result {
                    case .success(let urls):
                        Task { await library.importFiles(urls) }
                    case .failure:
                        break
                    }
                }
        }
    }

    @ViewBuilder
    private var content: some View {
        if library.isLoading && library.tracks.isEmpty {
            ProgressView("Leyendo la biblioteca…")
                .modifier(MiniPlayerInset())
        } else if library.tracks.isEmpty {
            ContentUnavailableView {
                Label("Sin música todavía", systemImage: "music.note")
            } description: {
                Text("Añade archivos MP3, M4A, FLAC o WAV desde la app Archivos o con el botón +.")
            } actions: {
                Button("Añadir música") {
                    isImporterPresented = true
                }
                .buttonStyle(.borderedProminent)
            }
            .modifier(MiniPlayerInset())
        } else if library.filteredTracks.isEmpty {
            // El reproductor sigue visible aunque la búsqueda no dé resultados.
            ContentUnavailableView.search(text: library.searchText)
                .modifier(MiniPlayerInset())
        } else {
            trackList
        }
    }

    private var trackList: some View {
        List {
            ForEach(Array(library.filteredTracks.enumerated()), id: \.element.id) { index, track in
                Button {
                    player.play(tracks: library.filteredTracks, startAt: index)
                } label: {
                    TrackRow(
                        track: track,
                        isCurrent: player.currentTrack?.id == track.id,
                        isPlaying: player.isPlaying
                    )
                }
                .buttonStyle(.plain)
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        Task { await library.delete(track) }
                    } label: {
                        Label("Borrar", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        // El reproductor pequeño se aplica a la lista (no al NavigationStack):
        // así el último tema se puede desplazar por encima de él.
        .modifier(MiniPlayerInset())
    }
}
