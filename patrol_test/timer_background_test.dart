import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';

import 'helpers/lifecycle_helpers.dart';
import 'helpers/timer_helpers.dart';

void main() {
  patrolTest('Timer shows the right time after returning from the background', (
    $,
  ) async {
    await bootstrap();
    await $('START').waitUntilVisible();
    final initial = secondsOnScreen($);
    await startTimer($);
    await waitUntilTimeIsBelow($, initial);

    // Start measuring right after a tick, to compare whole seconds.
    await waitUntilTimeIsBelow($, secondsOnScreen($));
    final before = secondsOnScreen($);
    final sinceBefore = Stopwatch()..start();

    await $.platform.mobile.pressHome();
    await waitForLifecycleState(AppLifecycleState.paused);
    // Android freezes apps in the background, but not the ones under test, so
    // the timer would keep ticking. Blocking the isolate stops the ticks.
    sleep(const Duration(seconds: 5));
    expect(
      WidgetsBinding.instance.lifecycleState,
      AppLifecycleState.paused,
      reason: 'The app left the background too early',
    );

    await $.platform.mobile.openApp();
    await waitForLifecycleState(AppLifecycleState.resumed);
    await $('PAUSE').waitUntilVisible();
    // The time is updated once a second, so let it tick after the return.
    await $.pump(const Duration(milliseconds: 1100));

    expect(
      before - secondsOnScreen($),
      // A second until the next tick and a half for rounding.
      closeTo(sinceBefore.elapsedMilliseconds / 1000, 1.5),
      reason: 'The time on the screen does not match the time passed',
    );
    await waitUntilTimeIsBelow($, secondsOnScreen($));

    // Cancels the notification, otherwise it stays scheduled on the device.
    await $('PAUSE').tap();
    await $('RESUME').waitUntilVisible();
  });
}
