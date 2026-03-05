import '../../domain/accent.dart';
import '../../domain/audio_selection.dart';
import '../../infra/settings_store.dart';
import 'pronunciation_hint_controller.dart';

class SettingsController {
  SettingsController({
    required SettingsStore settingsStore,
    required AudioSelection audioSelection,
    required PronunciationHintController pronunciationHintController,
  })  : _settingsStore = settingsStore,
        _audioSelection = audioSelection,
        _pronunciationHintController = pronunciationHintController;

  final SettingsStore _settingsStore;
  final AudioSelection _audioSelection;
  final PronunciationHintController _pronunciationHintController;

  void setWpm(int wpm) {
    if (_audioSelection.selectedWpm == wpm) {
      return;
    }
    _audioSelection.selectedWpm = wpm;
    _settingsStore.saveWpm(wpm);
  }

  void setAccent(Accent value) {
    if (_pronunciationHintController.accent == value) {
      return;
    }
    _settingsStore.saveAccent(value.key);
    _pronunciationHintController.setAccent(value);
  }

  void applySettings({
    required int wpm,
    required Accent accent,
    bool persist = false,
  }) {
    if (_audioSelection.selectedWpm != wpm) {
      _audioSelection.selectedWpm = wpm;
      if (persist) {
        _settingsStore.saveWpm(wpm);
      }
    }
    if (_pronunciationHintController.accent != accent) {
      _pronunciationHintController.setAccent(accent);
      if (persist) {
        _settingsStore.saveAccent(accent.key);
      }
    }
  }
}
