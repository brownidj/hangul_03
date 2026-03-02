import '../controllers/consonant_controller.dart';
import '../controllers/play_controller.dart';
import '../controllers/vertical_vowel_controller.dart';

class HangulCoordinator {
  const HangulCoordinator({
    required this.verticalVowelController,
    required this.consonantController,
    required this.playController,
  });

  final VerticalVowelController verticalVowelController;
  final ConsonantController consonantController;
  final PlayController playController;

  void start() {
    verticalVowelController.load();
    consonantController.load();
    playController.preload();
  }
}
