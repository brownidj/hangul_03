import 'package:flutter_test/flutter_test.dart';
import 'package:hangul_02/ui/controllers/panel_activation_controller.dart';

void main() {
  test('PanelActivationController toggles and notifies', () {
    final controller = PanelActivationController();
    var notifyCount = 0;
    controller.addListener(() => notifyCount++);

    expect(controller.leadingActive, isTrue);
    expect(controller.terminatingActive, isFalse);

    controller.setLeadingActive(false);
    expect(controller.leadingActive, isFalse);
    expect(notifyCount, 1);

    controller.setTerminatingActive(true);
    expect(controller.terminatingActive, isTrue);
    expect(notifyCount, 2);

    controller.setLeadingActive(false);
    controller.setTerminatingActive(true);
    expect(notifyCount, 2);
  });
}
