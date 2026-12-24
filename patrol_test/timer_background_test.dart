import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart' show closeTo, expect;
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/shared/const/app_keys.dart';

import 'helpers/seconds_left.dart';

void main() {
  patrolTest('Timer shows the real time left after the app was in background', (
    $,
  ) async {
    await bootstrap();

    // Start. The first start asks for the notification permission.
    await $(AppKeys.homeTimerButton).tap();
    if (await $.platform.mobile.isPermissionDialogVisible()) {
      await $.platform.mobile.grantPermissionWhenInUse();
    }
    await $.pump(const Duration(seconds: 2));
    final stopwatch = Stopwatch()..start();
    final before = secondsLeft($);

    // Minimize the app. No frames are drawn there, so pump() is not used.
    await $.platform.mobile.pressHome();
    await Future<void>.delayed(const Duration(seconds: 5));
    final backgroundState = $.tester.binding.lifecycleState;

    // Return. The timer needs up to a second to tick and update the text.
    await $.platform.mobile.openApp();
    await $.pump(const Duration(seconds: 1));
    final foregroundState = $.tester.binding.lifecycleState;
    final after = secondsLeft($);
    final elapsed = stopwatch.elapsedMilliseconds / 1000;

    expect(backgroundState, AppLifecycleState.paused);
    expect(foregroundState, AppLifecycleState.resumed);
    // The text shows whole seconds and changes once a second.
    expect(
      before - after,
      closeTo(elapsed, 1.5),
      reason: 'the time in the background is counted',
    );
  });
}
