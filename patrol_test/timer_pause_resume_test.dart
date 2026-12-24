import 'package:flutter_test/flutter_test.dart'
    show expect, greaterThan, lessThan;
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/shared/const/app_keys.dart';

import 'helpers/seconds_left.dart';

void main() {
  patrolTest('Timer counts down, stands still on pause and resumes', ($) async {
    const pauseDuration = Duration(seconds: 5);

    await bootstrap();
    await $(AppKeys.homeTimerTime).waitUntilVisible();
    final initial = secondsLeft($);

    // Start. The first start asks for the notification permission.
    await $(AppKeys.homeTimerButton).tap();
    if (await $.platform.mobile.isPermissionDialogVisible()) {
      await $.platform.mobile.grantPermissionWhenInUse();
    }
    await $.pump(const Duration(seconds: 3));
    final running = secondsLeft($);

    // Pause.
    await $(AppKeys.homeTimerButton).tap();
    final pauseStart = secondsLeft($);
    await $.pump(pauseDuration);
    final pauseEnd = secondsLeft($);

    // Resume.
    await $(AppKeys.homeTimerButton).tap();
    final resumed = secondsLeft($);
    await $.pump(const Duration(seconds: 3));
    final runningAgain = secondsLeft($);

    expect(running, lessThan(initial), reason: 'counts down after start');
    expect(pauseEnd, pauseStart, reason: 'stands still on pause');
    expect(
      resumed,
      greaterThan(pauseEnd - pauseDuration.inSeconds),
      reason: 'continues from the paused time, the pause is not counted',
    );
    expect(
      runningAgain,
      lessThan(pauseEnd),
      reason: 'counts down after resume',
    );
  });
}
