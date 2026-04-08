import 'package:flutter/foundation.dart';

class AnchorToggleState extends ChangeNotifier {
  bool _leadingSelected = true;
  bool _verticalVowelSelected = false;
  bool _horizontalVowelSelected = false;
  bool _terminatingSelected = false;

  bool get leadingSelected => _leadingSelected;
  bool get verticalVowelSelected => _verticalVowelSelected;
  bool get horizontalVowelSelected => _horizontalVowelSelected;
  bool get terminatingSelected => _terminatingSelected;

  void toggleLeading() {
    final bool next = !_leadingSelected;
    _leadingSelected = next;
    if (next) {
      _verticalVowelSelected = false;
      _horizontalVowelSelected = false;
    }
    notifyListeners();
  }

  void toggleVerticalVowel() {
    _verticalVowelSelected = !_verticalVowelSelected;
    _leadingSelected = false;
    _terminatingSelected = false;
    notifyListeners();
  }

  void toggleHorizontalVowel() {
    _horizontalVowelSelected = !_horizontalVowelSelected;
    _leadingSelected = false;
    _terminatingSelected = false;
    notifyListeners();
  }

  void toggleTerminating() {
    final bool next = !_terminatingSelected;
    _terminatingSelected = next;
    if (next) {
      _verticalVowelSelected = false;
      _horizontalVowelSelected = false;
    }
    notifyListeners();
  }

  void setSelections({
    required bool leadingSelected,
    required bool verticalVowelSelected,
    required bool horizontalVowelSelected,
    required bool terminatingSelected,
  }) {
    if (verticalVowelSelected || horizontalVowelSelected) {
      _leadingSelected = false;
      _verticalVowelSelected = verticalVowelSelected;
      _horizontalVowelSelected = horizontalVowelSelected;
      _terminatingSelected = false;
    } else {
      _leadingSelected = leadingSelected;
      _verticalVowelSelected = false;
      _horizontalVowelSelected = false;
      _terminatingSelected = terminatingSelected;
    }
    notifyListeners();
  }
}
