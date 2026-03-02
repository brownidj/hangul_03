import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'audio_constants.dart';

class AudioCacheStore {
  AudioCacheStore({String? cacheDirName})
      : _cacheDirName = cacheDirName ?? 'audio_cache';

  final String _cacheDirName;

  Future<File?> findCachedFile(String glyph, List<int> preferredWpm) async {
    final Directory dir = await _ensureCacheDir();
    for (final int wpm in preferredWpm) {
      final File file = File(_pathFor(dir, glyph, wpm));
      if (await file.exists()) {
        return file;
      }
    }
    return null;
  }

  Future<File> writeCachedFile({
    required String glyph,
    required int wpm,
    required List<int> bytes,
  }) async {
    final Directory dir = await _ensureCacheDir();
    final File file = File(_pathFor(dir, glyph, wpm));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  String _pathFor(Directory dir, String glyph, int wpm) {
    return '${dir.path}/${glyph}__${AudioConstants.voiceName}__${wpm}.wav';
  }

  Future<Directory> _ensureCacheDir() async {
    final Directory base = await getApplicationSupportDirectory();
    final Directory dir = Directory('${base.path}/$_cacheDirName');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }
}
