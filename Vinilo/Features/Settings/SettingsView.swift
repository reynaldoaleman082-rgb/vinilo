import SwiftUI

/// Ajustes: estado de la biblioteca y versión.
struct SettingsView: View {
    @Environment(LibraryStore.self) private var library

    var body: some View {
        NavigationStack {
            Form {
                Section("Biblioteca") {
                    LabeledContent("Canciones", value: "\(library.tracks.count)")
                    LabeledContent("Álbumes", value: "\(library.albums.count)")
                    LabeledContent("Espacio usado", value: Self.formatBytes(library.totalSize))
                    Button("Volver a escanear") {
                        Task { await library.reload() }
                    }
                }

                Section("Acerca de") {
                    LabeledContent("Versión", value: Self.appVersion)
                }
            }
            .modifier(MiniPlayerInset())
            .navigationTitle("Ajustes")
        }
    }

    private static func formatBytes(_ bytes: Int64) -> String {
        ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
    }

    private static var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "0.1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }
}
