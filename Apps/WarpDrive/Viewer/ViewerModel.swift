import AppKit
import Combine
import MetalKit
import UniformTypeIdentifiers

/// Coordinates the Mac viewer controls with the same renderer and ranges used
/// by the Apple TV app. The viewer is a desktop presentation of the paid tvOS
/// visual, not a second shader implementation.
@MainActor
final class ViewerModel: ObservableObject {
    struct Preset: Identifiable, Equatable {
        let id: String
        let title: String
        let palette: Int
        let speed: Double
        let density: Double
        let glow: Double
        let brightness: Double
    }

    static let palettes = ["Horizon", "Nebula", "Aurora", "Solar", "Frost"]
    static let presets = [
        Preset(id: "cruise", title: "Cruise", palette: 0, speed: 1, density: 1, glow: 1, brightness: 1),
        Preset(id: "drift", title: "Drift", palette: 2, speed: 0.5, density: 0.55, glow: 0.95, brightness: 0.8),
        Preset(id: "pulse", title: "Pulse", palette: 1, speed: 1.5, density: 1.3, glow: 1.3, brightness: 0.9),
        Preset(id: "flare", title: "Flare", palette: 3, speed: 2, density: 1.6, glow: 1.4, brightness: 1),
        Preset(id: "frost", title: "Frost", palette: 4, speed: 0.75, density: 0.85, glow: 0.95, brightness: 0.95)
    ]

    private enum DefaultsKey {
        static let palette = "viewer.palette"
        static let speed = "viewer.speed"
        static let glow = "viewer.glow"
        static let density = "viewer.density"
        static let brightness = "viewer.brightness"
    }

    @Published var palette: Int { didSet { settingsDidChange() } }
    @Published var speed: Double { didSet { settingsDidChange() } }
    @Published var glow: Double { didSet { settingsDidChange() } }
    @Published var density: Double { didSet { settingsDidChange() } }
    @Published var brightness: Double { didSet { settingsDidChange() } }

    @Published private(set) var isPaused = false
    @Published private(set) var controlsVisible = true
    @Published private(set) var isFullScreen = false
    @Published private(set) var rendererError: String?
    @Published private(set) var exportMessage: String?

    private weak var metalView: MTKView?
    private var renderer: FlightRenderer?
    private weak var window: NSWindow?
    private let defaults: UserDefaults
    private var hideControlsTask: DispatchWorkItem?
    private var clearExportMessageTask: DispatchWorkItem?
    private var localEventMonitor: Any?
    private var windowNotificationTokens: [NSObjectProtocol] = []

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        palette = min(4, max(0, defaults.integer(forKey: DefaultsKey.palette)))
        speed = Self.value(forKey: DefaultsKey.speed, in: defaults, fallback: 1, range: 0.25...2)
        glow = Self.value(forKey: DefaultsKey.glow, in: defaults, fallback: 1, range: 0.4...1.6)
        density = Self.value(forKey: DefaultsKey.density, in: defaults, fallback: 1, range: 0.35...1.6)
        brightness = Self.value(forKey: DefaultsKey.brightness, in: defaults, fallback: 1, range: 0.35...1)
    }

    deinit {
        hideControlsTask?.cancel()
        clearExportMessageTask?.cancel()
        if let localEventMonitor { NSEvent.removeMonitor(localEventMonitor) }
        for token in windowNotificationTokens { NotificationCenter.default.removeObserver(token) }
    }

    func attach(view: MTKView, renderer: FlightRenderer) {
        metalView = view
        self.renderer = renderer
        pushSettings()
        renderer.setPaused(isPaused)
        renderer.setActive(true)
        rendererError = nil
    }

    func detach(view: MTKView) {
        guard metalView === view else { return }
        renderer?.setActive(false)
        renderer = nil
        metalView = nil
    }

    func reportRendererError(_ message: String) { rendererError = message }

    func apply(_ preset: Preset) {
        palette = preset.palette
        speed = preset.speed
        density = preset.density
        glow = preset.glow
        brightness = preset.brightness
        showControlsTemporarily()
    }

    func togglePause() {
        isPaused.toggle()
        renderer?.setPaused(isPaused)
        showControlsTemporarily()
    }

    func toggleControls() {
        controlsVisible.toggle()
        if controlsVisible { scheduleControlsHide() } else { hideControlsTask?.cancel() }
    }

    func hideControls() { controlsVisible = false; hideControlsTask?.cancel() }

    func showControlsTemporarily() {
        controlsVisible = true
        scheduleControlsHide()
    }

    func pointerDidMove() {
        if !controlsVisible { controlsVisible = true }
        scheduleControlsHide()
    }

    func toggleFullScreen() {
        window?.toggleFullScreen(nil)
        showControlsTemporarily()
    }

    func replay() {
        renderer?.replay()
        showControlsTemporarily()
    }

    func attach(window: NSWindow) {
        guard self.window !== window else { return }
        removeWindowHooks()
        self.window = window
        window.title = "Warp Drive"
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.styleMask.insert(.fullSizeContentView)
        window.collectionBehavior.insert(.fullScreenPrimary)
        window.isMovableByWindowBackground = true
        window.backgroundColor = .black
        _ = window.setFrameAutosaveName("Warp Drive.Viewer")
        window.acceptsMouseMovedEvents = true
        isFullScreen = window.styleMask.contains(.fullScreen)

        let notifications = NotificationCenter.default
        windowNotificationTokens = [
            notifications.addObserver(forName: NSWindow.didEnterFullScreenNotification, object: window, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.isFullScreen = true }
            },
            notifications.addObserver(forName: NSWindow.didExitFullScreenNotification, object: window, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.isFullScreen = false }
            }
        ]
        let eventMask: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDown, .rightMouseDown]
        localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: eventMask) { [weak self] event in
            if event.window === self?.window { self?.pointerDidMove() }
            return event
        }
        scheduleControlsHide()
    }

    func exportCurrentFrame() {
        guard let window = metalView?.window, let image = renderer?.snapshot() else {
            showExportMessage("The viewer is not ready to export a frame.")
            return
        }
        let panel = NSSavePanel()
        panel.title = "Export Current Frame"
        panel.prompt = "Export"
        panel.nameFieldStringValue = "Warp Drive Frame.png"
        panel.allowedContentTypes = [.png]
        panel.canCreateDirectories = true
        panel.beginSheetModal(for: window) { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try ViewerFrameExporter.writePNG(image, to: url)
                self?.showExportMessage("Saved " + url.lastPathComponent)
            } catch {
                self?.showExportMessage("Export failed: " + error.localizedDescription)
            }
        }
    }

    private func settingsDidChange() {
        defaults.set(palette, forKey: DefaultsKey.palette)
        defaults.set(speed, forKey: DefaultsKey.speed)
        defaults.set(glow, forKey: DefaultsKey.glow)
        defaults.set(density, forKey: DefaultsKey.density)
        defaults.set(brightness, forKey: DefaultsKey.brightness)
        pushSettings()
    }

    private func pushSettings() {
        renderer?.update(speed: Float(speed), density: Float(density), glow: Float(glow), palette: palette, brightness: Float(brightness))
    }

    private func scheduleControlsHide() {
        hideControlsTask?.cancel()
        let task = DispatchWorkItem { [weak self] in self?.controlsVisible = false }
        hideControlsTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: task)
    }

    private func showExportMessage(_ message: String) {
        clearExportMessageTask?.cancel()
        exportMessage = message
        let task = DispatchWorkItem { [weak self] in self?.exportMessage = nil }
        clearExportMessageTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: task)
    }

    private func removeWindowHooks() {
        if let localEventMonitor { NSEvent.removeMonitor(localEventMonitor); self.localEventMonitor = nil }
        for token in windowNotificationTokens { NotificationCenter.default.removeObserver(token) }
        windowNotificationTokens.removeAll()
    }

    private static func value(forKey key: String, in defaults: UserDefaults, fallback: Double, range: ClosedRange<Double>) -> Double {
        let value = defaults.object(forKey: key) as? Double ?? fallback
        return min(max(value, range.lowerBound), range.upperBound)
    }
}
