# Architecture

## Layers

```
presentation/  →  application/  →  domain/
                      ↓
                   data/  →  audio_engine plugin
```

Widgets never call the native plugin directly. All playback goes through `AudioRepository` and use-case classes.

## Audio Engine (Darwin)

`AVAudioEngine` with dual `AVAudioPlayerNode` instances enables crossfades. Each player feeds a dedicated `AVAudioMixerNode` for per-track volume ramps (fade in/out). Position updates stream over an `EventChannel`.

## Project Files

Shows are saved as `.showaudio` (JSON). Tracks reference files by path or security-scoped bookmark (macOS/iOS). Waveform peaks are cached separately in app support storage.

## Cloud Storage (Phase 6 — Deferred)

Planned integrations:

- **Google Drive** — OAuth 2.0 + Drive API v3 for browse/import
- **Dropbox** — OAuth 2.0 + Files API
- **iCloud Drive** — Files app / `UIDocumentPicker` (lower effort on Apple platforms)

MVP uses local files and external disks only via file picker and drag-and-drop.
