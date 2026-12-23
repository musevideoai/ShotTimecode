/// Frame numbering systems for constant-rate editing timelines.
/// Drop-frame skips labels, never actual video frames.
public enum TimecodeRate: CaseIterable {
    case fps24, fps25, fps30, fps50, fps60
    case drop2997, drop5994

    private var nominal: Int {
        switch self {
        case .fps24: return 24
        case .fps25: return 25
        case .fps30, .drop2997: return 30
        case .fps50: return 50
        case .fps60, .drop5994: return 60
        }
    }

    private var skip: Int {
        switch self {
        case .drop2997: return 2
        case .drop5994: return 4
        default: return 0
        }
    }

    /// Number of actual frames before the timecode wraps at 24 hours.
    public var framesPerDay: Int { (nominal * 600 - 9 * skip) * 144 }

    /// Format a zero-based frame index. Returns nil outside a single timecode day.
    public func label(for frame: Int) -> String? {
        guard (0..<framesPerDay).contains(frame) else { return nil }
        let cycle = nominal * 600 - 9 * skip
        let rest = frame % cycle
        let shortMinutes = max(0, rest - skip) / (nominal * 60 - skip)
        let number = frame + skip * (9 * (frame / cycle) + shortMinutes)
        let seconds = number / nominal
        func pair(_ n: Int) -> String { n < 10 ? "0" + String(n) : String(n) }
        return pair(seconds / 3600) + ":" + pair(seconds / 60 % 60) + ":"
            + pair(seconds % 60) + (skip == 0 ? ":" : ";") + pair(number % nominal)
    }

    /// Parse HH:MM:SS:FF or HH:MM:SS;FF. Reject malformed and skipped labels.
    public func frame(for label: String) -> Int? {
        let bytes = Array(label.utf8)
        guard bytes.count == 11, bytes[2] == 58, bytes[5] == 58,
              bytes[8] == (skip == 0 ? 58 : 59) else { return nil }
        func pair(_ i: Int) -> Int? {
            guard (48...57).contains(bytes[i]), (48...57).contains(bytes[i+1]) else { return nil }
            return Int(bytes[i] - 48) * 10 + Int(bytes[i+1] - 48)
        }
        guard let h = pair(0), h < 24, let m = pair(3), m < 60,
              let s = pair(6), s < 60, let f = pair(9), f < nominal else { return nil }
        if m % 10 != 0 && s == 0 && f < skip { return nil }
        let minutes = h * 60 + m
        return (minutes * 60 + s) * nominal + f - skip * (minutes - minutes / 10)
    }
}
