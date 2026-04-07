import '../controllers/horizontal_vowel_controller.dart';
import '../controllers/consonant_controller.dart';
import '../../domain/play_mode.dart';
import '../effects/play_effects.dart';
import '../controllers/vertical_vowel_controller.dart';

class HangulUIService {
  const HangulUIService({
    required this.verticalVowelController,
    required this.consonantController,
    required this.horizontalVowelController,
    required this.playEffects,
  });

  final VerticalVowelController verticalVowelController;
  final ConsonantController consonantController;
  final HorizontalVowelController horizontalVowelController;
  final PlayEffects playEffects;

  void onNextConsonant() {
    consonantController.next();
  }

  void onPreviousConsonant() {
    consonantController.previous();
  }

  bool onNextVerticalVowel() {
    return verticalVowelController.next();
  }

  bool onPreviousVerticalVowel() {
    return verticalVowelController.previous();
  }

  bool onNextHorizontalVowel() {
    return horizontalVowelController.next();
  }

  bool onPreviousHorizontalVowel() {
    return horizontalVowelController.previous();
  }

  void resetVerticalVowelsToFirst() {
    verticalVowelController.resetToFirst();
  }

  void resetVerticalVowelsToLast() {
    verticalVowelController.resetToLast();
  }

  void resetHorizontalVowelsToFirst() {
    horizontalVowelController.resetToFirst();
  }

  void resetHorizontalVowelsToLast() {
    horizontalVowelController.resetToLast();
  }

  void onPlayTapped({
    required bool leadingActive,
    required bool verticalVowelActive,
    required bool horizontalVowelActive,
    String? syllableGlyph,
  }) {
    final bool effectiveVowelActive =
        verticalVowelActive || horizontalVowelActive;
    final String selectedVowel = horizontalVowelActive
        ? horizontalVowelController.currentVowel
        : verticalVowelController.currentVowel;
    final PlayMode mode = resolvePlayMode(
      leadingActive: leadingActive,
      vowelActive: effectiveVowelActive,
    );
    playEffects.play(
      mode: mode,
      consonant: consonantController.currentConsonant,
      vowel: selectedVowel,
      syllableGlyph: syllableGlyph,
    );
  }
}
