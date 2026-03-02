import '../../domain/audio_selection.dart';
import '../../domain/hangul_errors.dart';
import '../../domain/syllable_catalog.dart';
import '../../infra/audio_asset_player.dart';
import '../../infra/audio_cache_store.dart';
import '../../infra/audio_debug_logger.dart';
import '../../infra/syllable_yaml_loader.dart';
import '../../infra/tts_backend_client.dart';
import '../../infra/tts_service.dart';

class PlayController {
  PlayController({
    required SyllableYamlLoader loader,
    required AudioAssetPlayer audioPlayer,
    required AudioCacheStore cacheStore,
    required TtsBackendClient ttsClient,
    required TtsService ttsService,
    required AudioSelection selection,
    AudioDebugLogger? logger,
  })  : _loader = loader,
        _audioPlayer = audioPlayer,
        _cacheStore = cacheStore,
        _ttsClient = ttsClient,
        _ttsService = ttsService,
        _selection = selection,
        _logger = logger ?? const AudioDebugLogger();

  final SyllableYamlLoader _loader;
  final AudioAssetPlayer _audioPlayer;
  final AudioCacheStore _cacheStore;
  final TtsBackendClient _ttsClient;
  final TtsService _ttsService;
  final AudioSelection _selection;
  final AudioDebugLogger _logger;
  SyllableCatalog? _catalog;

  HangulError? _error;
  HangulError? get error => _error;

  Future<void> dispose() async {
    await _audioPlayer.dispose();
    await _ttsService.dispose();
    _ttsClient.dispose();
  }

  Future<void> preload() async {
    if (_catalog != null) {
      return;
    }
    _catalog = await _loader.loadCatalog();
  }

  Future<void> play({required String consonant, required String vowel}) async {
    _error = null;

    try {
      _catalog ??= await _loader.loadCatalog();
      final String? glyph =
          _catalog!.glyphFor(consonant: consonant, vowel: vowel);
      if (glyph == null) {
        _error = HangulError(
          HangulErrorCode.invalidFormat,
          'Syllable not found for $consonant+$vowel.',
        );
        return;
      }

      await _playGlyphWithFallback(glyph);
    } on HangulError catch (error) {
      _error = error;
    } catch (error) {
      _error = HangulError(
        HangulErrorCode.unknown,
        'Failed to play syllable.',
        cause: error,
      );
    }
  }

  Future<void> playGlyph(String glyph) async {
    _error = null;

    try {
      await _playGlyphWithFallback(glyph);
    } on HangulError catch (error) {
      _error = error;
    } catch (error) {
      _error = HangulError(
        HangulErrorCode.unknown,
        'Failed to play glyph.',
        cause: error,
      );
    }
  }

  Future<void> _playGlyphWithFallback(String glyph) async {
    final List<int> preferredWpm = _selection.buildPreferenceList();
    final bool playedAsset = await _audioPlayer.playGlyph(glyph, preferredWpm);
    if (playedAsset) {
      return;
    }

    final cached = await _cacheStore.findCachedFile(glyph, preferredWpm);
    if (cached != null) {
      await _audioPlayer.playFile(cached);
      return;
    }

    final int wpm = preferredWpm.first;
    final bytes = await _ttsClient.synthesize(text: glyph, wpm: wpm);
    _logger.backend(glyph, wpm);
    final file = await _cacheStore.writeCachedFile(
      glyph: glyph,
      wpm: wpm,
      bytes: bytes,
    );
    await _audioPlayer.playFile(file);
  }
}
