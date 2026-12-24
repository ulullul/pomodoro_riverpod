import 'package:flutter_test/flutter_test.dart'
    show expect, greaterThan, lessThan;
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/shared/const/app_keys.dart';

void main() {
  patrolTest('Timer counts down, stands still on pause and resumes', ($) async {
    const pauseDuration = Duration(seconds: 5);

    await bootstrap();
    await $(AppKeys.homeTimerTime).waitUntilVisible();
    final initial = _secondsLeft($);

    // Start. The first start asks for the notification permission.
    await $(AppKeys.homeTimerButton).tap();
    if (await $.platform.mobile.isPermissionDialogVisible()) {
      await $.platform.mobile.grantPermissionWhenInUse();
    }
    await $.pump(const Duration(seconds: 3));
    final running = _secondsLeft($);

    // Pause.
    await $(AppKeys.homeTimerButton).tap();
    final pauseStart = _secondsLeft($);
    await $.pump(pauseDuration);
    final pauseEnd = _secondsLeft($);

    // Resume.
    await $(AppKeys.homeTimerButton).tap();
    final resumed = _secondsLeft($);
    await $.pump(const Duration(seconds: 3));
    final runningAgain = _secondsLeft($);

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

/// The time shown on the screen as `mm:ss`, in seconds.
int _secondsLeft(PatrolIntegrationTester $) {
  final [minutes, seconds] = $(
    AppKeys.homeTimerTime,
  ).text!.split(':').map(int.parse).toList();
  return minutes * 60 + seconds;
}
