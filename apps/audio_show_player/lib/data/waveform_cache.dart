import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path_provider/path_provider.dart';

class WaveformCache {
  Future<Directory> _cacheDir() async {
    final dir = await getApplicationSupportDirectory();
    final cache = Directory('${dir.path}/waveform_cache');
    if (!await cache.exists()) {
      await cache.create(recursive: true);
    }
    return cache;
  }

  String _keyFor(String sourceUri) {
    return md5.convert(sourceUri.codeUnits).toString();
  }

  Future<List<double>?> load(String sourceUri) async {
    final file = File('${(await _cacheDir()).path}/${_keyFor(sourceUri)}.json');
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString()) as List<dynamic>;
    return json.map((e) => (e as num).toDouble()).toList();
  }

  Future<void> save(String sourceUri, List<double> peaks) async {
    final file = File('${(await _cacheDir()).path}/${_keyFor(sourceUri)}.json');
    await file.writeAsString(jsonEncode(peaks));
  }
}
