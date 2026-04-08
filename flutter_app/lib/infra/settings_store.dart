import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  static const String _keyAccent = 'pronunciation_accent';
  static const String _keyWpm = 'playback_wpm';
  static const String _keyControlScope = 'control_scope';
  static const String _keyStageIndex = 'stage_index';
  static const String _keyLeadingAnchorSelected = 'leading_anchor_selected';
  static const String _keyVerticalVowelAnchorSelected =
      'vertical_vowel_anchor_selected';
  static const String _keyHorizontalVowelAnchorSelected =
      'horizontal_vowel_anchor_selected';
  static const String _keyTerminatingAnchorSelected =
      'terminating_anchor_selected';
  static const String _keyIncludeSpecialSyllables = 'include_special_syllables';

  Future<String?> loadAccent() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAccent);
  }

  Future<String?> loadControlScope() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyControlScope);
  }

  Future<int?> loadWpm() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyWpm);
  }

  Future<int?> loadStageIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyStageIndex);
  }

  Future<bool?> loadLeadingAnchorSelected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLeadingAnchorSelected);
  }

  Future<bool?> loadVerticalVowelAnchorSelected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyVerticalVowelAnchorSelected);
  }

  Future<bool?> loadHorizontalVowelAnchorSelected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyHorizontalVowelAnchorSelected);
  }

  Future<bool?> loadTerminatingAnchorSelected() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyTerminatingAnchorSelected);
  }

  Future<bool?> loadIncludeSpecialSyllables() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIncludeSpecialSyllables);
  }

  Future<void> saveAccent(String accent) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAccent, accent);
  }

  Future<void> saveControlScope(String scope) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyControlScope, scope);
  }

  Future<void> saveWpm(int wpm) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyWpm, wpm);
  }

  Future<void> saveStageIndex(int stageIndex) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyStageIndex, stageIndex);
  }

  Future<void> saveLeadingAnchorSelected(bool selected) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLeadingAnchorSelected, selected);
  }

  Future<void> saveVerticalVowelAnchorSelected(bool selected) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVerticalVowelAnchorSelected, selected);
  }

  Future<void> saveHorizontalVowelAnchorSelected(bool selected) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHorizontalVowelAnchorSelected, selected);
  }

  Future<void> saveTerminatingAnchorSelected(bool selected) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyTerminatingAnchorSelected, selected);
  }

  Future<void> saveIncludeSpecialSyllables(bool include) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIncludeSpecialSyllables, include);
  }
}
