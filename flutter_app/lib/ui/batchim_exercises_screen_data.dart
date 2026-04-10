part of 'batchim_exercises_screen.dart';

extension _BatchimExercisesData on _BatchimExercisesScreenState {
  Future<Map<String, dynamic>> _loadExercises() async {
    final String raw =
        await rootBundle.loadString('assets/data/exercises.yaml');
    final Object? parsed = loadYaml(raw);
    if (parsed is! YamlMap) {
      return <String, dynamic>{};
    }
    return _toPlainMap(parsed);
  }

  Map<String, dynamic> _toPlainMap(YamlMap source) {
    final Map<String, dynamic> out = <String, dynamic>{};
    for (final Object? key in source.keys) {
      final Object? value = source[key];
      if (key == null) {
        continue;
      }
      out[key.toString()] = _normalizeYamlValue(value);
    }
    return out;
  }

  dynamic _normalizeYamlValue(Object? value) {
    if (value is YamlMap) {
      return _toPlainMap(value);
    }
    if (value is YamlList) {
      return value.map(_normalizeYamlValue).toList(growable: false);
    }
    return value;
  }

  List<MapEntry<String, dynamic>> _orderedSections(Map<String, dynamic> data) {
    final entries = data.entries.toList(growable: false);
    entries.sort((a, b) {
      final int ai = int.tryParse(a.key) ?? 0;
      final int bi = int.tryParse(b.key) ?? 0;
      return ai.compareTo(bi);
    });
    return entries;
  }

  Widget _exerciseCartouche({
    required String title,
    String? question,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD1D5DB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              if (question != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    question,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _buildExerciseB(Map<String, dynamic> data) {
    final sections = _orderedSections(data);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final section in sections) ...[
          Text(
            '${section.key}. ${(section.value as Map<String, dynamic>)['word']} -> '
            '${(section.value as Map<String, dynamic>)['bucket']}',
          ),
          if (section.key != sections.last.key) const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildExerciseC(Map<String, dynamic> data) {
    final sections = _orderedSections(data);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final section in sections) ...[
          Text(
            '${section.key}. Target: ${(section.value as Map<String, dynamic>)['target_ending']}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            ((section.value as Map<String, dynamic>)['options'] as List)
                .map((e) => e.toString())
                .join('  vs  '),
          ),
          if (section.key != sections.last.key) const SizedBox(height: 10),
        ],
      ],
    );
  }
}
