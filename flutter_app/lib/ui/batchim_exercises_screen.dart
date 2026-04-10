import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yaml/yaml.dart';

import '../domain/final_sound_set.dart';
import '../infra/tts_service.dart';
import 'presenters/hangul_presenter.dart';

part 'batchim_exercises_screen_data.dart';
part 'batchim_exercises_screen_exercise_a_view.dart';
part 'batchim_exercises_screen_exercise_a_logic.dart';

class BatchimExercisesScreen extends StatefulWidget {
  const BatchimExercisesScreen({
    super.key,
    required this.presenter,
  });

  final HangulPresenter presenter;

  @override
  State<BatchimExercisesScreen> createState() => _BatchimExercisesScreenState();
}

class _BatchimExercisesScreenState extends State<BatchimExercisesScreen> {
  late final Future<Map<String, dynamic>> _exercisesFuture = _loadExercises();
  late final TtsService _ttsService = TtsService();
  int _exerciseAIndex = 0;
  bool? _exerciseAAnswer;
  bool _isPlayingExerciseA = false;
  int _exerciseAPlayToken = 0;
  int? _playingExerciseACharIndex;
  bool _exerciseAHasPlayedAtLeastOnce = false;
  final Random _random = Random();
  final Map<String, List<String>> _exerciseARandomCharactersBySection =
      <String, List<String>>{};

  @override
  void dispose() {
    _exerciseAPlayToken++;
    unawaited(_ttsService.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Batchim Exercises')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFF9FAFB),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: FutureBuilder<Map<String, dynamic>>(
              future: _exercisesFuture,
              builder: (context, snapshot) {
                final bool isBatchimStage = widget.presenter.isBatchimStage;
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Could not load exercises.'),
                    ),
                  );
                }

                final all = snapshot.data!;
                final exerciseA =
                    (all['exercise_a'] as Map?)?.cast<String, dynamic>() ??
                        <String, dynamic>{};
                final exerciseB =
                    (all['exercise_b'] as Map?)?.cast<String, dynamic>() ??
                        <String, dynamic>{};
                final exerciseC =
                    (all['exercise_c'] as Map?)?.cast<String, dynamic>() ??
                        <String, dynamic>{};

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isBatchimStage) ...[
                        const Text(
                          'Exercises are intended for batchim stages.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _exerciseCartouche(
                        title: 'Exercise A',
                        question: _exerciseAQuestion(exerciseA),
                        child: _buildExerciseA(exerciseA),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFD1D5DB)),
                      const SizedBox(height: 14),
                      _exerciseCartouche(
                        title: 'Exercise B',
                        child: _buildExerciseB(exerciseB),
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1, color: Color(0xFFD1D5DB)),
                      const SizedBox(height: 14),
                      _exerciseCartouche(
                        title: 'Exercise C',
                        child: _buildExerciseC(exerciseC),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
