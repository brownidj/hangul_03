import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hangul_02/infra/settings_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SettingsStore persists and reads accent', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore();

    await store.saveAccent('american');
    final accent = await store.loadAccent();
    expect(accent, 'american');
  });

  test('SettingsStore persists and reads wpm', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore();

    await store.saveWpm(90);
    final wpm = await store.loadWpm();
    expect(wpm, 90);
  });

  test('SettingsStore persists and reads control scope', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore();

    await store.saveControlScope('consonant');
    final scope = await store.loadControlScope();
    expect(scope, 'consonant');
  });

  test('SettingsStore persists and reads stage index', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore();

    await store.saveStageIndex(2);
    final stageIndex = await store.loadStageIndex();
    expect(stageIndex, 2);
  });

  test('SettingsStore persists and reads include special syllables', () async {
    SharedPreferences.setMockInitialValues({});
    final store = SettingsStore();

    await store.saveIncludeSpecialSyllables(true);
    final include = await store.loadIncludeSpecialSyllables();
    expect(include, isTrue);
  });
}
