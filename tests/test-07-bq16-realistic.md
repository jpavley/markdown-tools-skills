# BQ16 Realistic Test File

This mirrors the structure of BQ16's CLAUDE.md with tables, font specs, and level data.

## Difficulty Levels

| Level | Bits | Range | Color | Description |
|-------|------|-------|-------|-------------|
| Nibble | 4 | 0-15 | Yellow | Basic 4-bit intro to binary |
| Ascii | 7 | 16-127 | Cyan | ASCII character range with 7 bits of data |
| Byte | 8 | 128-255 | Green | Full byte, common in computing fundamentals and memory addressing |
| Nobble | 10 | 256-1023 | Orange | Ten bits, uncommon size for practice |
| Tribble | 12 | 1024-4095 | Pink | Twelve bits, medium difficulty level |
| Gobble | 14 | 4096-16383 | Purple | Fourteen bits, advanced difficulty approaching word size |
| High Color | 16 | 16384-65535 | Red | Full 16-bit word, maximum difficulty and range, used in High Color displays |

## Font System

| Layout Type | BFS | Body | Heading | BitCell | BitOverlay |
|---|---|---|---|---|---|
| compactRegularVeryShort | 14pt | 14pt | 16pt | 12pt | 24pt |
| compactRegularShort | 15pt | 15pt | 17pt | 13pt | 25pt |
| compactRegular | 16pt | 16pt | 18pt | 14pt | 26pt |
| compactCompact | 15pt | 15pt | 17pt | 13pt | 25pt |
| regularCompact | 16pt | 16pt | 18pt | 14pt | 26pt |
| regularRegular | 21pt | 21pt | 23pt | 19pt | 31pt |

## Screen Navigation

| Screen | Status | Entry Point | Exit |
|--------|--------|-------------|------|
| Level Chooser | Spec-driven | LEVELS button | Selection or dismiss |
| Level Stats | Spec-driven | STATS button | Dismiss |
| Level Completed | Spec-driven | Round completion | CONTINUE or LEVELS |
| Round Complete | Spec-driven | Victory animation | CONTINUE |
| Level Start | Spec-driven | Level transition | Auto-advance |
| Help Menu | Spec-driven | HELP button | Dismiss |

## Architecture

The app uses `GameContainer` as the main orchestrator:

```swift
@Environment(\.gameContainer) private var container
```

Sub-models include:
- `container.game` — timer and state
- `container.level` — difficulty and stats
- `container.round` — current round and taps
- `container.ui` — navigation and modals

## Component Pattern

```swift
struct MyComponent: View {
    @Environment(\.layoutTheme) private var theme
    @Environment(\.gameContainer) private var container

    var body: some View {
        VStack(spacing: 10) {
            Text("Hello")
                .font(theme.bodyFont)
        }
    }
}
```

## Notes

- Canvas vs Simulator: always use simulator as source of truth
- Dynamic Type is locked to `.large`
- CRT effects use Metal shaders from CRTEffectsKit
