import 'dart:async';

import 'package:audio_engine/audio_engine.dart';
import 'package:flutter/services.dart';

export 'package:audio_engine/audio_engine.dart';

class AudioEngineDarwin extends AudioEnginePlatform {
  AudioEngineDarwin() {
    _eventChannel.receiveBroadcastStream().listen(
      (event) {
        if (event is Map) {
          final engineEvent = AudioEngineEvent.fromMap(event);
          _eventController.add(engineEvent);
        }
      },
      onError: (Object error) {
        _eventController.add(
          const AudioEngineEvent(
            state: AudioEngineState.stopped,
            error: 'Audio engine stream error',
          ),
        );
      },
    );
  }

  static const _methodChannel = MethodChannel('audio_engine_darwin');
  static const _eventChannel = EventChannel('audio_engine_darwin/events');

  final _eventController = StreamController<AudioEngineEvent>.broadcast();

  @override
  Stream<AudioEngineEvent> get events => _eventController.stream;

  @override
  Future<double> getDurationMs(String uri, {String? bookmark}) async {
    final result = await _methodChannel.invokeMethod<double>('getDurationMs', {
      'uri': uri,
      if (bookmark != null) 'bookmark': bookmark,
    });
    return result ?? 0;
  }

  @override
  Future<String?> createBookmark(String uri) async {
    return _methodChannel.invokeMethod<String>('createBookmark', {'uri': uri});
  }

  @override
  Future<void> play(AudioPlaybackConfig config) async {
    await _methodChannel.invokeMethod<void>('play', config.toMap());
  }

  @override
  Future<void> armNext(AudioPlaybackConfig config) async {
    await _methodChannel.invokeMethod<void>('armNext', config.toMap());
  }

  @override
  Future<void> pause() async {
    await _methodChannel.invokeMethod<void>('pause');
  }

  @override
  Future<void> stop() async {
    await _methodChannel.invokeMethod<void>('stop');
  }

  @override
  Future<List<double>> generateWaveformPeaks(
    String uri, {
    String? bookmark,
    int pointCount = 2000,
  }) async {
    final result = await _methodChannel.invokeMethod<List<dynamic>>(
      'generateWaveformPeaks',
      {
        'uri': uri,
        if (bookmark != null) 'bookmark': bookmark,
        'pointCount': pointCount,
      },
    );
    return result?.map((e) => (e as num).toDouble()).toList() ??
        List<double>.filled(pointCount, 0);
  }
}

void registerAudioEngineDarwin() {
  AudioEnginePlatform.instance = AudioEngineDarwin();
}
