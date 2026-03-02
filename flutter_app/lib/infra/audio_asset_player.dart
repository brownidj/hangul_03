import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'audio_constants.dart';
import 'audio_debug_flags.dart';
import 'audio_debug_logger.dart';

class AudioAssetPlayer {
  AudioAssetPlayer({AudioPlayer? player, AudioDebugLogger? logger})
      : _player = player,
        _logger = logger ?? const AudioDebugLogger();

  AudioPlayer? _player;
  final AudioDebugLogger _logger;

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
    for (final int wpm in preferredWpm) {
      final String asset =
          'audio/${glyph}__${AudioConstants.voiceName}__${wpm}.wav';
      if (await _assetExists(asset)) {
        return asset;
      }
    }
    return null;
  }

  Future<bool> _assetExists(String asset) async {
    try {
      await rootBundle.load('assets/$asset');
      return true;
    } catch (_) {
      return false;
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
