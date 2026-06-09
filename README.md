# Audio Show Player

Cross-platform live performance audio playback app for macOS, iOS, Windows, and Android.

## Features

- Import audio from local storage and external disks
- Drag-and-drop playlist with reorder
- Cue in/out points with waveform visualization
- Fade in, fade out, and crossfades
- Playback modes: Manual, Auto, Play All
- Show Mode and Edit Mode for live performance
- Save/load `.showaudio` project files

## Getting Started

```bash
export PATH="$HOME/flutter/bin:$PATH"
cd apps/audio_show_player
flutter pub get
flutter run -d macos
```

## Project Structure

- `apps/audio_show_player` — Flutter application
- `packages/audio_engine` — Audio engine Dart API
- `packages/audio_engine_darwin` — AVAudioEngine implementation (macOS/iOS)
- `packages/waveform_generator` — Waveform peak extraction

## Cloud Storage

Google Drive, Dropbox, and other cloud providers are planned for Phase 6. See `docs/architecture.md`.
