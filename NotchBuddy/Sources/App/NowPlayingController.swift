#if !APPSTORE
import Combine
import CoreFoundation
import Darwin
import Foundation

/// "Now Playing" del sistema (sesión 19): ¿suena algo en la Mac?
///
/// Apple Music y Spotify ya avisan con sus propias notificaciones
/// (`MusicController`, `SpotifyController`), pero Safari/YouTube,
/// Chrome o cualquier otra app solo aparecen en el Now Playing del
/// sistema, que vive en el framework privado MediaRemote.
///
/// Se carga por `dlopen` (sin enlazarlo en el proyecto) y todo tiene
/// nil-check: si el framework no carga, si falta un símbolo o si no
/// hay nada sonando, `isPlaying` es `false` y nada cambia — nunca un
/// crash. Sin permisos nuevos: la app no es sandboxed (firma ad-hoc)
/// y MediaRemote en macOS lo usan así las apps de menú sin
/// entitlement propio.
///
/// Cómo se entera: `MRMediaRemoteGetNowPlayingInfo` (tasa de
/// reproducción > 0 = suena) + notificación Darwin de cambio +
/// sondeo cada 5 s por si una app no avisa del cambio.
///
/// Singleton, @MainActor, GitHub build only (como los otros
/// controladores de música). No toca `MusicController.trackTitle`:
/// la voz sigue leyendo solo Apple Music.
@MainActor
final class NowPlayingController: ObservableObject {
    static let shared = NowPlayingController()

    /// ¿Suena algo ahora mismo en la Mac (cualquier app)?
    @Published private(set) var isPlaying = false

    /// `MRMediaRemoteGetNowPlayingInfo(queue, ^(info))`: el bloque
    /// recibe el diccionario del tema que suena (o nil).
    private typealias GetNowPlayingInfo = @convention(c) (
        DispatchQueue, @escaping @convention(block) (CFDictionary?) -> Void
    ) -> Void
    /// `MRMediaRemoteRegisterForNowPlayingNotifications(queue)`.
    private typealias RegisterForNotifications = @convention(c) (DispatchQueue) -> Void

    private let getInfo: GetNowPlayingInfo?
    private let registerNotifications: RegisterForNotifications?
    /// Se guarda el handle para que el framework no se descargue.
    private let libraryHandle: UnsafeMutableRawPointer?
    private var pollTimer: Timer?

    private init() {
        // Carga dinámica del framework privado: sin él no hay nada
        // que hacer y todo lo demás queda apagado.
        let path = "/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote"
        let handle = dlopen(path, RTLD_LAZY)
        libraryHandle = handle
        if let handle {
            if let sym = dlsym(handle, "MRMediaRemoteGetNowPlayingInfo") {
                getInfo = unsafeBitCast(sym, to: GetNowPlayingInfo.self)
            } else {
                getInfo = nil
            }
            if let sym = dlsym(handle, "MRMediaRemoteRegisterForNowPlayingNotifications") {
                registerNotifications = unsafeBitCast(sym, to: RegisterForNotifications.self)
            } else {
                registerNotifications = nil
            }
        } else {
            getInfo = nil
            registerNotifications = nil
        }

        guard getInfo != nil else { return }

        // Aviso de cambio (Darwin): al sonar, pausar o cambiar de tema.
        registerNotifications?(DispatchQueue.main)
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        CFNotificationCenterAddObserver(
            center, nil,
            { _, _, _, _, _ in
                Task { @MainActor in NowPlayingController.shared.refresh() }
            },
            "kMRMediaRemoteNowPlayingInfoDidChangeNotification" as CFString,
            nil,
            .deliverImmediately
        )
        // Sondeo cada 5 s por si una app no avisa del cambio.
        pollTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            Task { @MainActor in NowPlayingController.shared.refresh() }
        }
        refresh()
    }

    /// Lee el estado actual del sistema (tasa > 0 = suena).
    func refresh() {
        guard let getInfo else { return }
        getInfo(DispatchQueue.main) { info in
            // Sin `self`: el bloque es un bloque C; la tasa se saca
            // aquí (valor Sendable) y el salto a @MainActor va por Task.
            let rate = Self.playbackRate(in: info)
            Task { @MainActor in NowPlayingController.shared.setPlaying(rate > 0) }
        }
    }

    private func setPlaying(_ playing: Bool) {
        guard playing != isPlaying else { return }
        isPlaying = playing
    }

    /// Tasa de reproducción del diccionario de MediaRemote (1 = suena,
    /// 0 = pausa; sin diccionario o sin tasa = 0).
    nonisolated private static func playbackRate(in info: CFDictionary?) -> Double {
        guard let dict = info as NSDictionary?,
              let rate = dict["kMRMediaRemoteNowPlayingInfoPlaybackRate"] as? NSNumber
        else { return 0 }
        return rate.doubleValue
    }
}
#endif
