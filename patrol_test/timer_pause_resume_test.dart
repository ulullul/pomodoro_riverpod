import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/src/pages/home/widgets/timer/home_timer.dart';

void main() {
  patrolTest('Timer counts down, stops on pause and continues on resume', (
    $,
  ) async {
    await bootstrap();
    await $('START').waitUntilVisible();
    final initial = _secondsOnScreen($);

    await $('START').tap();
    // Asked on the first start only, the permission may be granted already.
    if (await $.platform.mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 3),
    )) {
      await $.platform.mobile.grantPermissionWhenInUse();
    }
    await $('PAUSE').waitUntilVisible();
    await _waitUntilTimeIsBelow($, initial);
    await _waitUntilTimeIsBelow($, _secondsOnScreen($));

    await $('PAUSE').tap();
    await $('RESUME').waitUntilVisible();
    final paused = _secondsOnScreen($);
    // Longer than a few ticks, checked on the way and not only at the end.
    for (var i = 0; i < 10; i++) {
      await $.pump(const Duration(milliseconds: 500));
      expect(_secondsOnScreen($), paused, reason: 'The time moved on pause');
    }

    final sinceResume = Stopwatch()..start();
    await $('RESUME').tap();
    await $('PAUSE').waitUntilVisible();
    // Fails if the timer starts from the beginning instead of continuing.
    await _waitUntilTimeIsBelow($, paused);
    expect(
      paused - _secondsOnScreen($),
      // One second for rounding.
      lessThanOrEqualTo(sinceResume.elapsed.inSeconds + 1),
      reason: 'The time spent on pause was subtracted',
    );
    await _waitUntilTimeIsBelow($, _secondsOnScreen($));

    // Cancels the notification, otherwise it stays scheduled on the device.
    await $('PAUSE').tap();
    await $('RESUME').waitUntilVisible();
  });
}

/// The time shown by the timer, `mm:ss`, in seconds.
int _secondsOnScreen(PatrolIntegrationTester $) {
  final text = $(HomeTimer).$(RegExp(r'^\d{2}:\d{2}$')).text!;
  final [minutes, seconds] = text.split(':').map(int.parse).toList();
  return minutes * 60 + seconds;
}

Future<void> _waitUntilTimeIsBelow(
  PatrolIntegrationTester $,
  int seconds,
) async {
  final stopwatch = Stopwatch()..start();
  while (_secondsOnScreen($) >= seconds) {
    if (stopwatch.elapsed > const Duration(seconds: 5)) {
      fail('The time is ${_secondsOnScreen($)} s, expected below $seconds s');
    }
    await $.pump(const Duration(milliseconds: 100));
  }
}
