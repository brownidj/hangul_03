part of 'batchim_exercises_screen.dart';

extension _BatchimExercisesExerciseAView on _BatchimExercisesScreenState {
  Widget _buildExerciseA(Map<String, dynamic> data) {
    final sections = _orderedSections(data);
    if (sections.isEmpty) {
      return const Text('No Exercise A data available.');
    }

    final int safeIndex = _exerciseAIndex.clamp(0, sections.length - 1);
    final section = sections[safeIndex];
    final Map<String, dynamic> sectionData =
        (section.value as Map).cast<String, dynamic>();
    final List<String> characters = _randomExerciseACharactersForSection(
      sectionKey: section.key,
      sectionData: sectionData,
      allExerciseAData: data,
    );
    final _ExerciseAResult result = _deriveExerciseAResult(characters);
    final bool hasAnswer = _exerciseAAnswer != null;
    final bool isCorrect =
        hasAnswer && _exerciseAAnswer == result.sameFinalSound;
    final bool controlsEnabled = _exerciseAHasPlayedAtLeastOnce;
    final bool newSelectionEnabled = controlsEnabled && hasAnswer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            FilledButton.tonal(
              onPressed: () {
                setState(() {
                  _exerciseAPlayToken++;
                  _isPlayingExerciseA = false;
                  _playingExerciseACharIndex = null;
                  _exerciseAIndex =
                      (_exerciseAIndex - 1 + sections.length) % sections.length;
                  _exerciseAAnswer = null;
                  _exerciseARandomCharactersBySection.clear();
                });
              },
              child: const Text(
                '<',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Set ${section.key} of ${sections.length}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              onPressed: () {
                setState(() {
                  _exerciseAPlayToken++;
                  _isPlayingExerciseA = false;
                  _playingExerciseACharIndex = null;
                  _exerciseAIndex = (_exerciseAIndex + 1) % sections.length;
                  _exerciseAAnswer = null;
                  _exerciseARandomCharactersBySection.clear();
                });
              },
              child: const Text(
                '>',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: RichText(
                text: TextSpan(
                  children: [
                    for (var i = 0; i < characters.length; i++) ...[
                      TextSpan(
                        text: characters[i],
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: _playingExerciseACharIndex == i
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: _playingExerciseACharIndex == i
                              ? const Color(0xFFFF6A00)
                              : const Color(0xFF111827),
                        ),
                      ),
                      if (i != characters.length - 1)
                        const TextSpan(
                          text: '  /  ',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<bool>(
                      value: true,
                      groupValue: _exerciseAAnswer,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity:
                          const VisualDensity(horizontal: -4, vertical: -4),
                      onChanged: controlsEnabled
                          ? (value) {
                              setState(() {
                                _exerciseAAnswer = value;
                              });
                            }
                          : null,
                    ),
                    Text(
                      'Yes',
                      style: TextStyle(
                        fontWeight:
                            controlsEnabled ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<bool>(
                      value: false,
                      groupValue: _exerciseAAnswer,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity:
                          const VisualDensity(horizontal: -4, vertical: -4),
                      onChanged: controlsEnabled
                          ? (value) {
                              setState(() {
                                _exerciseAAnswer = value;
                              });
                            }
                          : null,
                    ),
                    Text(
                      'No',
                      style: TextStyle(
                        fontWeight:
                            controlsEnabled ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(width: 10),
            ActionChip(
              label: SizedBox(
                width: 34,
                child: Text(
                  'New',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight:
                        newSelectionEnabled ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
              onPressed: newSelectionEnabled
                  ? () {
                      setState(() {
                        _exerciseAPlayToken++;
                        _isPlayingExerciseA = false;
                        _playingExerciseACharIndex = null;
                        _exerciseAAnswer = null;
                        _exerciseARandomCharactersBySection.remove(section.key);
                      });
                      final List<String> refreshed =
                          _randomExerciseACharactersForSection(
                        sectionKey: section.key,
                        sectionData: sectionData,
                        allExerciseAData: data,
                      );
                      unawaited(_playExerciseACharacters(refreshed));
                    }
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ActionChip(
              avatar: const Icon(Icons.volume_up, size: 18),
              label: Text(
                _isPlayingExerciseA ? 'Playing...' : 'Play',
                style: TextStyle(
                  fontWeight:
                      _isPlayingExerciseA ? FontWeight.w400 : FontWeight.w700,
                ),
              ),
              onPressed: _isPlayingExerciseA
                  ? null
                  : () => _playExerciseACharacters(characters),
            ),
            if (hasAnswer) ...[
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEE2E2),
                    border: Border.all(
                      color: isCorrect
                          ? const Color(0xFF86EFAC)
                          : const Color(0xFFFCA5A5),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${isCorrect ? 'Correct.' : 'Not quite.'} ${_feedbackExplanationForDisplay(result.explanation, characters.length)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Future<void> _playExerciseACharacters(List<String> characters) async {
    final int token = ++_exerciseAPlayToken;
    setState(() {
      _isPlayingExerciseA = true;
      _playingExerciseACharIndex = null;
      _exerciseAHasPlayedAtLeastOnce = true;
    });
    for (var i = 0; i < characters.length; i++) {
      if (!mounted || token != _exerciseAPlayToken) {
        break;
      }
      setState(() {
        _playingExerciseACharIndex = i;
      });
      final String character = characters[i];
      await widget.presenter.uiService.playEffects.playController.playGlyph(
        character,
      );
      if (!mounted || token != _exerciseAPlayToken) {
        break;
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    if (!mounted || token != _exerciseAPlayToken) {
      return;
    }
    setState(() {
      _isPlayingExerciseA = false;
      _playingExerciseACharIndex = null;
    });
  }
}
