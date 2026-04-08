import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import 'audio_constants.dart';
import 'audio_debug_flags.dart';
import 'audio_debug_logger.dart';

class AudioAssetPlayer {
  AudioAssetPlayer({AudioPlayer? player, AudioDebugLogger? logger})
      : _player = player,
        _logger = logger ?? const AudioDebugLogger();

  AudioPlayer? _player;
  final AudioDebugLogger _logger;
  bool _audioIndexLoadAttempted = false;
  Map<String, String> _audioIndex = const {};

  Future<AudioPlayer> _ensurePlayer() async {
    final AudioPlayer player = _player ?? AudioPlayer();
    _player = player;
    return player;
  }

  Future<bool> playGlyph(String glyph, List<int> preferredWpm) async {
    if (AudioDebugFlags.forceBackend) {
      return false;
    }
    final String? assetPath = await _resolveAssetPath(glyph, preferredWpm);
    if (assetPath == null) {
      return false;
    }
    final AudioPlayer player = await _ensurePlayer();
    await player.stop();
    _logger.asset(assetPath);
    await player.play(AssetSource(assetPath));
    return true;
  }

  Future<void> playFile(File file) async {
    final AudioPlayer player = await _ensurePlayer();
    await player.stop();
    _logger.cache(file.path);
    await player.play(DeviceFileSource(file.path));
  }

  Future<String?> _resolveAssetPath(
    String glyph,
    List<int> preferredWpm,
  ) async {
    await _ensureAudioIndexLoaded();
    for (final int wpm in preferredWpm) {
      final String? indexed = _assetPathFromIndex(glyph, wpm);
      if (indexed != null && await _assetExists(indexed)) {
        return indexed;
      }
      final String fallback =
          'audio/${glyph}__${AudioConstants.voiceName}__${wpm}.wav';
      if (await _assetExists(fallback)) {
        return fallback;
      }
    }
    return null;
  }

  @visibleForTesting
  Future<String?> resolveAssetPathForTesting(
    String glyph,
    List<int> preferredWpm,
  ) {
    return _resolveAssetPath(glyph, preferredWpm);
  }

  Future<void> _ensureAudioIndexLoaded() async {
    if (_audioIndexLoadAttempted) {
      return;
    }
    _audioIndexLoadAttempted = true;
    try {
      final String yamlText =
          await rootBundle.loadString('assets/data/audio_index.yaml');
      _audioIndex = _parseAudioIndex(yamlText);
    } catch (_) {
      _audioIndex = const {};
    }
  }

  String? _assetPathFromIndex(String glyph, int wpm) {
    final String key = _audioIndexKey(glyph, wpm);
    return _audioIndex[key];
  }

  Map<String, String> _parseAudioIndex(String yamlText) {
    final YamlMap doc = loadYaml(yamlText) as YamlMap;
    final YamlMap? index = doc['audio_index'] as YamlMap?;
    if (index == null) {
      return const {};
    }
    final Map<String, String> parsed = {};
    for (final entry in index.entries) {
      final String? key = entry.key is String ? entry.key as String : null;
      final String? value =
          entry.value is String ? entry.value as String : null;
      if (key == null || key.isEmpty || value == null || value.isEmpty) {
        continue;
      }
      parsed[key] = value;
    }
    return parsed;
  }

  String _audioIndexKey(String glyph, int wpm) => '$glyph|$wpm';

  Future<bool> _assetExists(String asset) async {
    try {
      await rootBundle.load('assets/$asset');
      return true;
    } catch (_) {
      return File('assets/$asset').existsSync();
    }
  }

  Future<void> dispose() async {
    final AudioPlayer? player = _player;
    if (player == null) {
      return;
    }
    await player.dispose();
  }
}
