import 'package:flutter_test/flutter_test.dart' show expect, isTrue, lessThan;
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/shared/const/app_keys.dart';

import 'helpers/seconds_left.dart';

// The first start needs a fresh installation. A Patrol develop session installs
// the app once, so each branch has its own file to run in its own session.
void main() {
  patrolTest('Timer works when the notification permission is granted', (
    $,
  ) async {
    await bootstrap();

    await $(AppKeys.homeTimerButton).tap();
    final isDialogShown = await $.platform.mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 10),
    );
    expect(isDialogShown, isTrue, reason: 'the first start asks to notify');
    await $.platform.mobile.grantPermissionWhenInUse();

    // Lets the app redraw after the dialog is closed.
    await $.pump(const Duration(seconds: 1));
    final afterDialog = secondsLeft($);
    await $.pump(const Duration(seconds: 3));
    final later = secondsLeft($);

    expect(
      later,
      lessThan(afterDialog),
      reason: 'counts down after the dialog',
    );
  });
}
