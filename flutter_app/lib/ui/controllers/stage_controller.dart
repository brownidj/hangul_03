import 'package:flutter/foundation.dart';

import '../../domain/teaching_stage.dart';

class StageController extends ChangeNotifier {
  StageController({
    required List<TeachingStage> stages,
    int initialIndex = 0,
  })  : _stages = stages,
        _index = initialIndex.clamp(0, stages.length - 1);

  final List<TeachingStage> _stages;
  int _index;

  TeachingStage get currentStage => _stages[_index];
  String get stageName => currentStage.name;
  List<int> get teachingStages => currentStage.teachingStages;
  bool get hasPrevious => _index > 0;
  bool get hasNext => _index < _stages.length - 1;

  bool previous() {
    if (!hasPrevious) {
      return false;
    }
    _index -= 1;
    notifyListeners();
    return true;
  }

  bool next() {
    if (!hasNext) {
      return false;
    }
    _index += 1;
    notifyListeners();
    return true;
  }
}
