import '../../domain/play_mode.dart';
import '../controllers/play_controller.dart';

class PlayEffects {
  const PlayEffects({required this.playController});

  final PlayController playController;

  Future<void> play({
    required PlayMode mode,
    required String consonant,
    required String vowel,
  }) {
    switch (mode) {
      case PlayMode.leadingOnly:
        return playController.playGlyph(consonant);
      case PlayMode.vowelOnly:
        return playController.playGlyph(vowel);
      case PlayMode.syllable:
        return playController.play(consonant: consonant, vowel: vowel);
      case PlayMode.none:
        return Future.value();
    }
  }
}
