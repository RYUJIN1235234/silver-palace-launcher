// silver-display: keeps the game below the camera housing (notch) of a MacBook's built-in display.
// Built by build-app.sh (on its own, not with app/*.swift) into Contents/Resources/silver-display; silverctl.sh runs it (setting notch_fit).
//
//   silver-display info          notch=0, or notch=1 current=WxH safe=WxH (points) for the built-in display
//   silver-display hold <file>   writes its pid to <file>, switches the built-in display to the same mode without the
//                                notch strip (same width, scale and refresh rate, the height below the camera housing),
//                                prints "ok WxH", and keeps it while <file> holds its pid. It ends on SIGTERM/SIGINT/SIGHUP
//                                or when the file is gone or names another pid. The change is made "for this app only", so macOS
//                                puts the old mode back as soon as this process ends, even if it is killed or crashes.
import AppKit
import CoreGraphics

struct NotchMode {
    let display: CGDirectDisplayID
    let current: CGDisplayMode
    let safe: CGDisplayMode
}

func notchMode() -> NotchMode? {
    for screen in NSScreen.screens {
        guard let n = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else { continue }
        let id = CGDirectDisplayID(n.uint32Value)
        let inset = screen.safeAreaInsets.top
        guard CGDisplayIsBuiltin(id) != 0, inset > 0, let cur = CGDisplayCopyDisplayMode(id) else { continue }
        let opts = [kCGDisplayShowDuplicateLowResolutionModes: kCFBooleanTrue] as CFDictionary
        guard let modes = CGDisplayCopyAllDisplayModes(id, opts) as? [CGDisplayMode] else { return nil }
        let want = Double(cur.height) - Double(inset)
        let fits = modes.filter { m in
            m.width == cur.width && m.pixelWidth == cur.pixelWidth && m.height < cur.height && m.isUsableForDesktopGUI()
                && (cur.refreshRate == 0 || abs(m.refreshRate - cur.refreshRate) < 0.5)
        }
        // The mode whose height is closest to the screen minus the notch strip, and no further off than half of it.
        guard let safe = fits.min(by: { abs(Double($0.height) - want) < abs(Double($1.height) - want) }),
              abs(Double(safe.height) - want) <= Double(inset) / 2 else { return nil }
        return NotchMode(display: id, current: cur, safe: safe)
    }
    return nil
}

func size(_ m: CGDisplayMode) -> String { "\(m.width)x\(m.height)" }

func pidFileIsMine(_ path: String) -> Bool {
    guard let s = try? String(contentsOfFile: path, encoding: .utf8) else { return false }
    return s.trimmingCharacters(in: .whitespacesAndNewlines) == String(getpid())
}

@main
struct SilverDisplay {
    static func main() {
        let args = CommandLine.arguments
        switch args.count > 1 ? args[1] : "" {
        case "info":
            if let m = notchMode() { print("notch=1 current=\(size(m.current)) safe=\(size(m.safe))") } else { print("notch=0") }
        case "hold" where args.count > 2:
            let file = args[2]
            guard (try? "\(getpid())\n".write(toFile: file, atomically: true, encoding: .utf8)) != nil else {
                print("error=pidfile"); exit(1)
            }
            guard let m = notchMode() else { print("notch=0"); exit(0) }
            var cfg: CGDisplayConfigRef?
            guard CGBeginDisplayConfiguration(&cfg) == .success,
                  CGConfigureDisplayWithDisplayMode(cfg, m.display, m.safe, nil) == .success,
                  CGCompleteDisplayConfiguration(cfg, .forAppOnly) == .success else {
                if cfg != nil { CGCancelDisplayConfiguration(cfg) }
                print("error=switch"); exit(1)
            }
            print("ok \(size(m.safe))")
            fflush(stdout)
            for sig in [SIGTERM, SIGINT, SIGHUP] { signal(sig) { _ in CGRestorePermanentDisplayConfiguration(); exit(0) } }
            while pidFileIsMine(file) { sleep(2) }
            CGRestorePermanentDisplayConfiguration()
        default:
            FileHandle.standardError.write("usage: silver-display info | hold <pid file>\n".data(using: .utf8)!)
            exit(2)
        }
    }
}
