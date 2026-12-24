import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';

import 'helpers/timer_helpers.dart';

void main() {
  patrolTest('Timer counts down, stops on pause and continues on resume', (
    $,
  ) async {
    await bootstrap();
    await $('START').waitUntilVisible();
    final initial = secondsOnScreen($);

    await $('START').tap();
    // Asked on the first start only, the permission may be granted already.
    if (await $.platform.mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 3),
    )) {
      await $.platform.mobile.grantPermissionWhenInUse();
    }
    await $('PAUSE').waitUntilVisible();
    await waitUntilTimeIsBelow($, initial);
    await waitUntilTimeIsBelow($, secondsOnScreen($));

    await $('PAUSE').tap();
    await $('RESUME').waitUntilVisible();
    final paused = secondsOnScreen($);
    // Longer than a few ticks, checked on the way and not only at the end.
    for (var i = 0; i < 10; i++) {
      await $.pump(const Duration(milliseconds: 500));
      expect(secondsOnScreen($), paused, reason: 'The time moved on pause');
    }

    final sinceResume = Stopwatch()..start();
    await $('RESUME').tap();
    await $('PAUSE').waitUntilVisible();
    // Fails if the timer starts from the beginning instead of continuing.
    await waitUntilTimeIsBelow($, paused);
    expect(
      paused - secondsOnScreen($),
      // One second for rounding.
      lessThanOrEqualTo(sinceResume.elapsed.inSeconds + 1),
      reason: 'The time spent on pause was subtracted',
    );
    await waitUntilTimeIsBelow($, secondsOnScreen($));

    // Cancels the notification, otherwise it stays scheduled on the device.
    await $('PAUSE').tap();
    await $('RESUME').waitUntilVisible();
  });
}
