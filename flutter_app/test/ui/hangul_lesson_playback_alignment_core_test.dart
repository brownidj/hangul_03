import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/domain/accent.dart';
import 'package:hangul_02/ui/presenters/hangul_presenter.dart';

import '../helpers/stage9_audio_test_data.dart';
import 'helpers/hangul_lesson_playback_alignment_harness.dart';
import 'helpers/hangul_presenter_stage_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Lesson samples display expected glyph and resolve expected WAV',
      () async {
    final fixture = await buildAlignmentFixture();
    final presenter = fixture.presenter;
    final player = fixture.audioPlayer;
    final audioIndex = await loadAudioIndexMap();

    Future<void> assertPlaybackForCurrentGlyph() async {
      final int before = player.records.length;
      final String glyph = presenter.hangulGlyph;
      expect(glyph, isNotEmpty);
      presenter.onPlayTapped();
      await waitForRecordCount(player, before + 1);
      final PlaybackRecord record = player.records.last;
      final String key = '$glyph|120';
      expect(record.glyph, glyph);
      expect(record.preferredWpm, fixture.audioSelection.buildPreferenceList());
      expect(record.resolvedPath, audioIndex[key]);
    }

    await selectStage(presenter, 0);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'v1');
    expect(presenter.hangulGlyph, '가');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 1);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'v2');
    expect(presenter.hangulGlyph, '기');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 2);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'vb');
    expect(presenter.hangulGlyph, '개');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 3);
    await selectConsonant(presenter, 'ㅋ');
    await selectVerticalVowel(presenter, 'v1');
    expect(presenter.hangulGlyph, '카');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 4);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'vy1');
    expect(presenter.hangulGlyph, '갸');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 5);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'vy2');
    expect(presenter.hangulGlyph, '걔');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 6);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'vw1');
    expect(presenter.hangulGlyph, '과');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 7);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'vw2');
    expect(presenter.hangulGlyph, '괘');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 8);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'v1');
    await selectFinalConsonant(presenter, 'ㄱ');
    expect(presenter.hangulGlyph, '각');
    await assertPlaybackForCurrentGlyph();

    await selectStage(presenter, 9);
    await selectConsonant(presenter, 'ㄱ');
    await selectVerticalVowel(presenter, 'v1');
    await selectFinalConsonant(presenter, 'ㄱ');
    expect(presenter.hangulGlyph, '각');
    await assertPlaybackForCurrentGlyph();
  });

  test('Anchored vowel consonant step auto-plays updated glyph for lessons 1-8',
      () async {
    final fixture = await buildAlignmentFixture();
    final presenter = fixture.presenter;
    final player = fixture.audioPlayer;
    final audioIndex = await loadAudioIndexMap();

    for (var stage = 0; stage <= 7; stage++) {
      await selectStage(presenter, stage);
      await selectConsonant(presenter, 'ㄱ');
      await selectVerticalVowel(presenter, 'v1');

      presenter.applySettings(
        wpm: 120,
        accent: Accent.british,
        leadingAnchorSelected: false,
        verticalVowelAnchorSelected: true,
        horizontalVowelAnchorSelected: false,
        terminatingAnchorSelected: false,
      );
      expect(presenter.verticalVowelAnchorSelected, isTrue);

      final int beforeSeed = player.records.length;
      presenter.onPlayTapped();
      await waitForRecordCount(player, beforeSeed + 1);

      final int beforeStep = player.records.length;
      presenter.onNextConsonant();
      await waitForRecordCount(player, beforeStep + 1);
      await settleStageTransition();

      final PlaybackRecord record = player.records.last;
      final String glyph = presenter.hangulGlyph;
      expect(glyph, isNotEmpty, reason: 'stage ${stage + 1} glyph empty');
      expect(record.glyph, glyph,
          reason: 'stage ${stage + 1} glyph/play mismatch');
      expect(record.resolvedPath, audioIndex['$glyph|120']);
    }
  });
}
