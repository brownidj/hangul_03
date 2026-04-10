part of 'batchim_exercises_screen.dart';

extension _BatchimExercisesExerciseALogic on _BatchimExercisesScreenState {
  List<String> _randomExerciseACharactersForSection({
    required String sectionKey,
    required Map<String, dynamic> sectionData,
    required Map<String, dynamic> allExerciseAData,
  }) {
    final int targetCount = _sampleSizeForSection(sectionData);
    final int noRatePercent = _noRatePercentForSection(sectionData);
    final List<String>? cached =
        _exerciseARandomCharactersBySection[sectionKey];
    if (cached != null && cached.length == targetCount) {
      return cached;
    }

    final List<String> explicitCharacters =
        _stringListFromMap(sectionData, <String>['characters']);
    if (explicitCharacters.isNotEmpty) {
      final Map<String, List<String>> byBucket =
          _charactersByBucket(explicitCharacters);
      final bool mixedRound = _random.nextInt(100) < noRatePercent;
      final List<String> selected = mixedRound
          ? _pickMixedBucketRound(byBucket, targetCount)
          : _pickSameBucketRound(byBucket, targetCount);
      selected.shuffle(_random);
      _exerciseARandomCharactersBySection[sectionKey] = selected;
      return selected;
    }

    final List<String> sectionCorrect =
        _stringListFromMap(sectionData, <String>['correct_characters']);
    final List<String> sectionIncorrect =
        _stringListFromMap(sectionData, <String>['incorrect_characters']);
    if (sectionCorrect.isNotEmpty) {
      final bool mixedRound = _random.nextInt(100) < noRatePercent;
      final List<String> selected = mixedRound
          ? _pickMixedFromPools(sectionCorrect, sectionIncorrect, targetCount)
          : _pickRandomDistinct(sectionCorrect, targetCount);
      selected.shuffle(_random);
      _exerciseARandomCharactersBySection[sectionKey] = selected;
      return selected;
    }

    final List<String> allCharacters =
        _allExerciseACharacters(allExerciseAData);
    final Map<String, List<String>> byBucket =
        _charactersByBucket(allCharacters);
    final bool mixedRound = _random.nextInt(100) < noRatePercent;
    final List<String> selected = mixedRound
        ? _pickMixedBucketRound(byBucket, targetCount)
        : _pickSameBucketRound(byBucket, targetCount);

    selected.shuffle(_random);
    _exerciseARandomCharactersBySection[sectionKey] = selected;
    return selected;
  }

  List<String> _pickMixedFromPools(
    List<String> correctPool,
    List<String> incorrectPool,
    int targetCount,
  ) {
    if (incorrectPool.isEmpty || targetCount <= 1) {
      return _pickRandomDistinct(correctPool, targetCount);
    }
    final int correctCount = targetCount - 1;
    final List<String> selected = <String>[
      ..._pickRandomDistinct(correctPool, correctCount),
      ..._pickRandomDistinct(incorrectPool, 1),
    ].toSet().toList(growable: true);
    if (selected.length < targetCount) {
      final List<String> extra = _pickRandomDistinct(
        <String>[...correctPool, ...incorrectPool],
        targetCount - selected.length,
      );
      selected.addAll(extra.where((String word) => !selected.contains(word)));
    }
    return selected.take(targetCount).toList(growable: false);
  }

  int _sampleSizeForSection(Map<String, dynamic> sectionData) {
    final Object? raw = sectionData['sample_size'];
    if (raw is int && raw > 0) {
      return raw;
    }
    return 4;
  }

  int _noRatePercentForSection(Map<String, dynamic> sectionData) {
    final Object? raw = sectionData['no_rate_percent'];
    if (raw is int) {
      if (raw < 0) {
        return 0;
      }
      if (raw > 100) {
        return 100;
      }
      return raw;
    }
    return 40;
  }

  List<String> _allExerciseACharacters(Map<String, dynamic> exerciseA) {
    final List<String> all = <String>[];
    for (final section in _orderedSections(exerciseA)) {
      final Map<String, dynamic> data =
          (section.value as Map).cast<String, dynamic>();
      all.addAll(_stringListFromMap(data, <String>['correct_characters']));
      all.addAll(_stringListFromMap(data, <String>['characters']));
      all.addAll(_stringListFromMap(data, <String>['incorrect_characters']));
    }
    return all.toSet().toList(growable: false);
  }

  Map<String, List<String>> _charactersByBucket(List<String> words) {
    final Map<String, List<String>> grouped = <String, List<String>>{};
    for (final String word in words) {
      final String? bucket = FinalSoundSet.finalBucketForWord(word);
      if (bucket == null) {
        continue;
      }
      grouped.putIfAbsent(bucket, () => <String>[]).add(word);
    }
    return grouped;
  }

  List<String> _pickSameBucketRound(
    Map<String, List<String>> byBucket,
    int targetCount,
  ) {
    final List<MapEntry<String, List<String>>> candidates = byBucket.entries
        .where((entry) => entry.value.toSet().length >= targetCount)
        .toList(growable: false);
    if (candidates.isEmpty) {
      return _pickMixedBucketRound(byBucket, targetCount);
    }
    final MapEntry<String, List<String>> pick =
        candidates[_random.nextInt(candidates.length)];
    return _pickRandomDistinct(pick.value, targetCount);
  }

  List<String> _pickMixedBucketRound(
    Map<String, List<String>> byBucket,
    int targetCount,
  ) {
    final List<MapEntry<String, List<String>>> entries = byBucket.entries
        .where((entry) => entry.value.isNotEmpty)
        .toList(growable: false);
    if (entries.length < 2) {
      return _pickSameBucketRound(byBucket, targetCount);
    }
    entries.shuffle(_random);
    final List<String> primary =
        entries[0].value.toSet().toList(growable: false);
    final List<String> secondary =
        entries[1].value.toSet().toList(growable: false);

    final int firstBucketCount = targetCount <= 2 ? 1 : targetCount - 1;
    final List<String> selected = <String>[
      ..._pickRandomDistinct(primary, firstBucketCount),
      ..._pickRandomDistinct(secondary, 1),
    ].toSet().toList(growable: true);

    if (selected.length < targetCount) {
      final List<String> all = entries
          .expand((entry) => entry.value)
          .toSet()
          .toList(growable: false);
      final List<String> remaining = all
          .where((String word) => !selected.contains(word))
          .toList(growable: false);
      remaining.shuffle(_random);
      selected.addAll(remaining.take(targetCount - selected.length));
    }

    return selected.take(targetCount).toList(growable: false);
  }

  List<String> _stringListFromMap(
      Map<String, dynamic> source, List<String> keys) {
    for (final String key in keys) {
      final Object? raw = source[key];
      if (raw is List) {
        return raw.map((e) => e.toString()).toList(growable: false);
      }
    }
    return const <String>[];
  }

  List<String> _pickRandomDistinct(List<String> source, int count) {
    final List<String> values = source.toSet().toList(growable: false);
    if (values.isEmpty || count <= 0) {
      return const <String>[];
    }
    final int target = count > values.length ? values.length : count;
    final List<String> pool = List<String>.from(values);
    pool.shuffle(_random);
    return pool.take(target).toList(growable: false);
  }

  String _exerciseAQuestion(Map<String, dynamic> exerciseAData) {
    final sections = _orderedSections(exerciseAData);
    if (sections.isEmpty) {
      return 'Do these end with the same final sound?';
    }
    final int safeIndex = _exerciseAIndex.clamp(0, sections.length - 1);
    final Map<String, dynamic> sectionData =
        (sections[safeIndex].value as Map).cast<String, dynamic>();
    final Object? question = sectionData['question'];
    final int sampleSize = _sampleSizeForSection(sectionData);
    if (question is String && question.trim().isNotEmpty) {
      final String text = question.trim();
      if (sampleSize == 2) {
        return text.replaceAll(RegExp(r'\ball\b', caseSensitive: false), 'bot');
      }
      return text;
    }
    return 'Do these end with the same final sound?';
  }

  String _feedbackExplanationForDisplay(String explanation, int count) {
    String normalized = explanation.trim();
    normalized = normalized.replaceFirst(RegExp(r'^(Yes|No)[\.,]\s*'), '');
    if (normalized.isNotEmpty) {
      normalized = '${normalized[0].toUpperCase()}${normalized.substring(1)}';
    }
    if (normalized.startsWith('Endings')) {
      normalized = normalized.replaceFirst('Endings', 'The endings');
    }
    if (count != 2) {
      return normalized;
    }
    final String bothNormalized = normalized.replaceAll(
      RegExp(r'\ball\b', caseSensitive: false),
      'both',
    );
    if (bothNormalized.isEmpty) {
      return bothNormalized;
    }
    return '${bothNormalized[0].toUpperCase()}${bothNormalized.substring(1)}';
  }

  _ExerciseAResult _deriveExerciseAResult(List<String> words) {
    final Map<String, String> buckets = <String, String>{};
    final Map<String, String> ipaByWord = <String, String>{};
    for (final String word in words) {
      final String? bucket = FinalSoundSet.finalBucketForWord(word);
      final String? ipa = FinalSoundSet.finalIpaForWord(word);
      if (bucket == null || ipa == null) {
        return _ExerciseAResult(
          sameFinalSound: false,
          explanation: 'Could not determine final sound for "$word".',
        );
      }
      buckets[word] = bucket;
      ipaByWord[word] = ipa;
    }

    final Set<String> uniqueBuckets = buckets.values.toSet();
    if (uniqueBuckets.length == 1) {
      final String bucket = uniqueBuckets.first;
      final String ipa = ipaByWord.values.first;
      return _ExerciseAResult(
        sameFinalSound: true,
        explanation: 'Yes. All words end in the $bucket-final bucket [$ipa].',
      );
    }

    final String detail = words
        .map((word) => '$word -> ${buckets[word]} [${ipaByWord[word]}]')
        .join(', ');
    return _ExerciseAResult(
      sameFinalSound: false,
      explanation: 'No. Endings differ: $detail.',
    );
  }
}

class _ExerciseAResult {
  const _ExerciseAResult({
    required this.sameFinalSound,
    required this.explanation,
  });

  final bool sameFinalSound;
  final String explanation;
}
