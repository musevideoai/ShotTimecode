# ShotTimecode

Convert a zero-based video frame index into an editing timecode and back.
Use it in a Swift shot logger to share frame-specific review notes.
There are no runtime dependencies or network calls.

## Why does the label jump?

At 29.97 drop-frame, two adjacent frames have the labels
`00:00:59;29` and `00:01:00;02`. The clock skips two labels at the
start of each minute except every tenth minute. At 59.94 it skips four.
All frames stay in the edit.

## Install

Add this dependency to a Swift 5.7 or newer package.

```swift
.package(url: "https://github.com/musevideoai/ShotTimecode.git", from: "1.0.0")
```

Add `.product(name: "ShotTimecode", package: "ShotTimecode")` to the target.

## Example

```swift
import ShotTimecode

let clock = TimecodeRate.drop2997
print(clock.label(for: 1800) ?? "out of range") // 00:01:00;02
print(clock.frame(for: "00:10:00;00") ?? -1)    // 17982
assert(clock.frame(for: "00:01:00;00") == nil)
```

Use a colon before the frame number for integer rates (24, 25, 30, 50,
60) and a semicolon for drop-frame rates (30000/1001 and 60000/1001).
Use the timeline rate and an index relative to midnight. For instance, a
shot starting at 01:00:00;00 in a 29.97 drop-frame timeline starts at
index 107892. Add the shot-relative frame offset before formatting.

Each conversion covers one 24-hour timecode day. Invalid or skipped
labels and indices outside that day return nil. For variable frame rate
sources, conform the footage to the editing timeline first.

Run `swift test` to verify the boundary cases and round trips.

MIT license. Maintained by [Muse Video](https://muse-video.ai/).
