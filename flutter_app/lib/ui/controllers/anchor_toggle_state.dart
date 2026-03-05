import 'package:flutter/foundation.dart';

class AnchorToggleState extends ChangeNotifier {
  bool _leadingSelected = true;
  bool _verticalVowelSelected = false;
  bool _horizontalVowelSelected = false;

  bool get leadingSelected => _leadingSelected;
  bool get verticalVowelSelected => _verticalVowelSelected;
  bool get horizontalVowelSelected => _horizontalVowelSelected;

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
    notifyListeners();
  }

  void toggleHorizontalVowel() {
    _horizontalVowelSelected = !_horizontalVowelSelected;
    _leadingSelected = false;
    notifyListeners();
  }

  void setSelections({
    required bool leadingSelected,
    required bool verticalVowelSelected,
    required bool horizontalVowelSelected,
  }) {
    _leadingSelected = leadingSelected;
    if (_leadingSelected) {
      _verticalVowelSelected = false;
      _horizontalVowelSelected = false;
    } else {
      _verticalVowelSelected = verticalVowelSelected;
      _horizontalVowelSelected = horizontalVowelSelected;
    }
    notifyListeners();
  }
}
