part of 'hangul_presenter.dart';

enum BatchimActivityMode {
  learn,
  exerciseA,
  exerciseB,
  exerciseC,
}

class BatchimExerciseAQuestion {
  const BatchimExerciseAQuestion({
    required this.prompt,
    required this.words,
    required this.sameFinalSound,
    required this.explanation,
  });

  final String prompt;
  final List<String> words;
  final bool sameFinalSound;
  final String explanation;
}

class BatchimExerciseBQuestion {
  const BatchimExerciseBQuestion({
    required this.word,
    required this.correctBucket,
  });

  final String word;
  final String correctBucket;
}

class BatchimExerciseCQuestion {
  const BatchimExerciseCQuestion({
    required this.leftWord,
    required this.rightWord,
    required this.targetEnding,
    required this.correctSide,
    required this.explanation,
  });

  final String leftWord;
  final String rightWord;
  final String targetEnding;
  final int correctSide;
  final String explanation;
}

const List<BatchimExerciseAQuestion> _batchimExerciseAQuestions =
    <BatchimExerciseAQuestion>[
  BatchimExerciseAQuestion(
    prompt: 'Do these end with the same final sound?',
    words: ['옷', '낮', '꽃', '빛'],
    sameFinalSound: true,
    explanation:
        'Yes. In final position, these neutralize to the ㄷ-family clipped [t̚] ending.',
  ),
  BatchimExerciseAQuestion(
    prompt: 'Do these end with the same final sound?',
    words: ['국', '굴'],
    sameFinalSound: false,
    explanation: 'No. 국 ends in ㄱ-final [k̚], while 굴 ends in ㄹ-final [l].',
  ),
  BatchimExerciseAQuestion(
    prompt: 'Do these end with the same final sound?',
    words: ['밥', '갑'],
    sameFinalSound: true,
    explanation: 'Yes. Both end in the ㅂ-final clipped [p̚] sound.',
  ),
];

const List<BatchimExerciseBQuestion> _batchimExerciseBQuestions =
    <BatchimExerciseBQuestion>[
  BatchimExerciseBQuestion(word: '국', correctBucket: 'ㄱ'),
  BatchimExerciseBQuestion(word: '눈', correctBucket: 'ㄴ'),
  BatchimExerciseBQuestion(word: '옷', correctBucket: 'ㄷ'),
  BatchimExerciseBQuestion(word: '발', correctBucket: 'ㄹ'),
  BatchimExerciseBQuestion(word: '밤', correctBucket: 'ㅁ'),
  BatchimExerciseBQuestion(word: '밥', correctBucket: 'ㅂ'),
  BatchimExerciseBQuestion(word: '강', correctBucket: 'ㅇ'),
];

const List<BatchimExerciseCQuestion> _batchimExerciseCQuestions =
    <BatchimExerciseCQuestion>[
  BatchimExerciseCQuestion(
    leftWord: '밤',
    rightWord: '밥',
    targetEnding: 'm',
    correctSide: 0,
    explanation: '밤 ends with ㅁ-final [m]. 밥 ends with ㅂ-final [p̚].',
  ),
  BatchimExerciseCQuestion(
    leftWord: '강',
    rightWord: '감',
    targetEnding: 'ng',
    correctSide: 0,
    explanation: '강 ends with ㅇ-final [ŋ]. 감 ends with ㅁ-final [m].',
  ),
  BatchimExerciseCQuestion(
    leftWord: '밥',
    rightWord: '박',
    targetEnding: 'clipped p',
    correctSide: 0,
    explanation: '밥 ends with ㅂ-final [p̚]. 박 ends with ㄱ-final [k̚].',
  ),
  BatchimExerciseCQuestion(
    leftWord: '옷',
    rightWord: '온',
    targetEnding: 'clipped t',
    correctSide: 0,
    explanation: '옷 ends in the ㄷ-family [t̚]. 온 ends with ㄴ-final [n].',
  ),
];

const List<String> _batchimBuckets = <String>[
  'ㄱ',
  'ㄴ',
  'ㄷ',
  'ㄹ',
  'ㅁ',
  'ㅂ',
  'ㅇ'
];
