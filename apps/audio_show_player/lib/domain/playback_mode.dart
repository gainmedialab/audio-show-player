enum PlaybackMode {
  manual,
  auto,
  playAll;

  String get label => switch (this) {
        PlaybackMode.manual => 'Manual',
        PlaybackMode.auto => 'Auto',
        PlaybackMode.playAll => 'Play All',
      };
}
