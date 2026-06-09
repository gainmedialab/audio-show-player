import 'package:audio_engine_darwin/audio_engine_darwin.dart';
import 'package:flutter/material.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerAudioEngineDarwin();
  runApp(const AudioShowApp());
}
