import 'package:flutter/foundation.dart';

class PanelActivationController extends ChangeNotifier {
  bool _leadingActive = true;
  bool _terminatingActive = false;

  bool get leadingActive => _leadingActive;
  bool get terminatingActive => _terminatingActive;

  void setLeadingActive(bool value) {
    if (_leadingActive == value) {
      return;
    }
    _leadingActive = value;
    notifyListeners();
  }

  void setTerminatingActive(bool value) {
    if (_terminatingActive == value) {
      return;
    }
    _terminatingActive = value;
    notifyListeners();
  }
}
