import SwiftUI

/// Rejilla de álbumes y detalle con sus canciones.
struct AlbumsView: View {
    @Environment(LibraryStore.self) private var library

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        NavigationStack {
            Group {
                if library.albums.isEmpty {
                    ContentUnavailableView(
                        "Sin álbumes",
                        systemImage: "square.stack",
                        description: Text("Los álbumes aparecen cuando tu música tiene etiquetas.")
                    )
                    .modifier(MiniPlayerInset())
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 20) {
                            ForEach(library.albums) { album in
                                NavigationLink(value: album) {
                                    AlbumCard(album: album)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                    .modifier(MiniPlayerInset())
                    .navigationDestination(for: AlbumGroup.self) { album in
                        AlbumDetailView(album: album)
                    }
                }
            }
            .navigationTitle("Álbumes")
        }
    }
}

/// Tarjeta de un álbum en la rejilla.
struct AlbumCard: View {
    let album: AlbumGroup

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ArtworkView(data: album.artwork, cornerRadius: 12)
            Text(album.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
            Text(album.artist)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Álbum \(album.title), de \(album.artist)")
    }
}

/// Detalle de un álbum: carátula, botón de reproducir y lista de canciones.
struct AlbumDetailView: View {
    let album: AlbumGroup
    @Environment(PlayerStore.self) private var player

    var body: some View {
        List {
            Section {
                HStack(spacing: 16) {
                    ArtworkView(data: album.artwork, fixedSize: 88, cornerRadius: 10)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(album.title)
                            .font(.headline)
                        Text(album.artist)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("\(album.tracks.count) canciones")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)

                Button {
                    player.play(tracks: album.tracks, startAt: 0)
                } label: {
                    Label("Reproducir álbum", systemImage: "play.fill")
                }
                .buttonStyle(.borderedProminent)
            }

            Section("Canciones") {
                ForEach(Array(album.tracks.enumerated()), id: \.element.id) { index, track in
                    Button {
                        player.play(tracks: album.tracks, startAt: index)
                    } label: {
                        TrackRow(
                            track: track,
                            isCurrent: player.currentTrack?.id == track.id,
                            isPlaying: player.isPlaying
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .modifier(MiniPlayerInset())
        .navigationTitle(album.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
