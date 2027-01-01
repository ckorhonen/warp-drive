import AppKit
import MetalKit

/// Renders review stills through the same macOS FlightRenderer used by the
/// app target. The window is borderless and never captures user content.
@main
struct ViewerCheck {
    @MainActor static func main() throws {
        _ = NSApplication.shared
        let size = NSRect(x: 0, y: 0, width: 2880, height: 1800)
        let surface = MTKView(frame: size, device: MTLCreateSystemDefaultDevice())
        let window = NSWindow(contentRect: size,
                              styleMask: .borderless,
                              backing: .buffered,
                              defer: false)
        window.contentView = surface
        guard let renderer = FlightRenderer(view: surface) else { fatalError("Metal unavailable") }
        surface.drawableSize = size.size
        renderer.setPaused(true)

        let frames: [(String, Float, Float, Float, Int, Float)] = [
            ("01-cruise-horizon", 1.0, 1.0, 1.0, 0, 1.0),
            ("02-drift-aurora", 0.5, 0.55, 0.95, 2, 0.8),
            ("03-pulse-nebula", 1.5, 1.3, 1.3, 1, 0.9),
            ("04-flare-solar", 2.0, 1.6, 1.4, 3, 1.0),
            ("05-frost", 0.75, 0.85, 0.95, 4, 0.95)
        ]
        let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        for (name, speed, density, glow, palette, brightness) in frames {
            renderer.update(speed: speed,
                            density: density,
                            glow: glow,
                            palette: palette,
                            brightness: brightness)
            surface.draw()
            guard let frame = renderer.snapshot() else { fatalError("GPU snapshot failed for \(name)") }
            try ViewerFrameExporter.writePNG(frame, to: output.appendingPathComponent(name + ".png"))
            guard frame.width == 2880, frame.height == 1800 else { fatalError("Wrong surface size") }
        }
        print("Five 2880 × 1800 Warp Drive PNGs exported")
    }
}
