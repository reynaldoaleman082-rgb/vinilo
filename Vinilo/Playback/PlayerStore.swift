import AVFoundation
import MediaPlayer
import Observation

/// Guarda los observadores de notificaciones y los da de baja al liberarse.
/// Va aparte porque el `deinit` de una clase aislada al MainActor no puede
/// tocar sus propiedades.
private final class NotificationTokens {
    private var tokens: [NSObjectProtocol] = []

    func add(_ token: NSObjectProtocol) {
        tokens.append(token)
    }

    deinit {
        for token in tokens {
            NotificationCenter.default.removeObserver(token)
        }
    }
}

/// Coordina la cola, el reproductor real y los controles del sistema.
@MainActor
@Observable
final class PlayerStore {
    private(set) var queue = PlaybackQueue()
    private(set) var isPlaying = false
    private(set) var elapsed: TimeInterval = 0
    private(set) var duration: TimeInterval = 0
    private(set) var errorMessage: String?

    private let audio = AudioPlayer()
    private let notificationTokens = NotificationTokens()
    private var progressTask: Task<Void, Never>?

    var currentTrack: Track? { queue.currentTrack }
    var isShuffleEnabled: Bool { queue.shuffleEnabled }
    var repeatMode: RepeatMode { queue.repeatMode }

    init() {
        // El reproductor avisa en el hilo principal al terminar una pista.
        audio.onFinish = { [weak self] in
            Task { @MainActor in
                self?.handleTrackFinished()
            }
        }
        registerRemoteCommands()
        observeAudioSession()
    }

    // MARK: - API pública

    /// Empieza a reproducir la lista indicada desde una posición concreta.
    func play(tracks: [Track], startAt index: Int) {
        queue.setTracks(tracks, startAt: index)
        startCurrentTrack()
    }

    func togglePlayPause() {
        guard currentTrack != nil else { return }
        if isPlaying {
            pause()
        } else {
            resume()
        }
    }

    func pause() {
        audio.pause()
        isPlaying = false
        stopProgress()
        publishNowPlaying()
    }

    func resume() {
        guard currentTrack != nil else { return }
        audio.play()
        isPlaying = true
        startProgress()
        publishNowPlaying()
    }

    func next() {
        if queue.next(automatic: false) != nil {
            startCurrentTrack()
        } else {
            stopPlayback()
        }
    }

    func previous() {
        // Como en cualquier reproductor: si ya avanzó, reinicia la pista.
        if elapsed > 3 {
            seek(to: 0)
            return
        }
        if queue.previous() != nil {
            startCurrentTrack()
        } else {
            seek(to: 0)
        }
    }

    func seek(to time: TimeInterval) {
        audio.seek(to: time)
        elapsed = time
        publishNowPlaying()
    }

    func toggleShuffle() {
        queue.toggleShuffle()
        publishNowPlaying()
    }

    func cycleRepeatMode() {
        queue.repeatMode = queue.repeatMode.next
        publishNowPlaying()
    }

    // MARK: - Reproducción

    private func startCurrentTrack() {
        guard let track = queue.currentTrack else {
            stopPlayback()
            return
        }

        do {
            try audio.load(url: track.url)
            audio.play()
            isPlaying = true
            duration = audio.duration
            elapsed = 0
            errorMessage = nil
            startProgress()
            publishNowPlaying()
        } catch {
            isPlaying = false
            errorMessage = "No se pudo reproducir \(track.title)."
            // Pasa a la siguiente para no quedarse atascado en una pista rota.
            if queue.next(automatic: true) != nil {
                startCurrentTrack()
            } else {
                stopPlayback()
            }
        }
    }

    private func handleTrackFinished() {
        if queue.next(automatic: true) != nil {
            startCurrentTrack()
        } else {
            stopPlayback()
        }
    }

    private func stopPlayback() {
        audio.stop()
        isPlaying = false
        elapsed = 0
        duration = 0
        stopProgress()
        publishNowPlaying()
    }

    /// Actualiza la barra de progreso cada medio segundo.
    private func startProgress() {
        stopProgress()
        progressTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(500))
                guard let self, self.isPlaying else { return }
                self.elapsed = self.audio.currentTime
            }
        }
    }

    private func stopProgress() {
        progressTask?.cancel()
        progressTask = nil
    }

    private func publishNowPlaying() {
        NowPlayingCenter.update(
            track: currentTrack,
            isPlaying: isPlaying,
            elapsed: elapsed,
            duration: duration
        )
    }

    // MARK: - Controles del sistema

    /// Botones de la pantalla de bloqueo y de los auriculares.
    private func registerRemoteCommands() {
        let center = MPRemoteCommandCenter.shared()

        _ = center.playCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.resume() }
            return .success
        }

        _ = center.pauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.pause() }
            return .success
        }

        _ = center.togglePlayPauseCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.togglePlayPause() }
            return .success
        }

        _ = center.nextTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.next() }
            return .success
        }

        _ = center.previousTrackCommand.addTarget { [weak self] _ in
            Task { @MainActor in self?.previous() }
            return .success
        }

        _ = center.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard let event = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            let position = event.positionTime
            Task { @MainActor in self?.seek(to: position) }
            return .success
        }
    }

    /// Pausa al recibir una llamada y al desconectar los auriculares.
    private func observeAudioSession() {
        let center = NotificationCenter.default

        notificationTokens.add(
            center.addObserver(
                forName: AVAudioSession.interruptionNotification,
                object: nil,
                queue: .main
            ) { [weak self] notification in
                guard let info = notification.userInfo,
                      let raw = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                      let type = AVAudioSession.InterruptionType(rawValue: raw) else {
                    return
                }
                let optionsRaw = info[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0

                Task { @MainActor in
                    switch type {
                    case .began:
                        self?.pause()
                    case .ended:
                        let options = AVAudioSession.InterruptionOptions(rawValue: optionsRaw)
                        if options.contains(.shouldResume) {
                            self?.resume()
                        }
                    @unknown default:
                        break
                    }
                }
            }
        )

        notificationTokens.add(
            center.addObserver(
                forName: AVAudioSession.routeChangeNotification,
                object: nil,
                queue: .main
            ) { [weak self] notification in
                guard let raw = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
                      let reason = AVAudioSession.RouteChangeReason(rawValue: raw) else {
                    return
                }
                // Al quitar los auriculares se pausa en vez de sonar por el altavoz.
                if reason == .oldDeviceUnavailable {
                    Task { @MainActor in self?.pause() }
                }
            }
        )
    }
}
