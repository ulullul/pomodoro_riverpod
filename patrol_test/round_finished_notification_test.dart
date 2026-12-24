import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart' show expect, isTrue;
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/shared/const/app_keys.dart';
import 'package:pomodorro/src/data/data_sources/timer_settings/timer_settings_data_source_provider.dart';
import 'package:pomodorro/src/data/models/timer_settings.dart';

import '../test/helpers/fake_timer_settings_data_source.dart';
import 'helpers/seconds_left.dart';

void main() {
  patrolTest('Tapping the finished round notification opens the next round', (
    $,
  ) async {
    // Every round has its own duration, so the time on the screen shows which
    // round it is.
    final settings = TimerSettings(
      pomodoro: 15,
      shortBreak: 300,
      longBreak: 900,
    );
    await bootstrap(
      overrides: [
        timerSettingsDataSourceProvider.overrideWithValue(
          FakeTimerSettingsDataSource(settings),
        ),
      ],
    );

    // Start. The first start asks for the notification permission.
    await $(AppKeys.homeTimerButton).tap();
    if (await $.platform.mobile.isPermissionDialogVisible()) {
      await $.platform.mobile.grantPermissionWhenInUse();
    }

    // Minimize the app until the round is finished. No frames are drawn there,
    // so pump() is not used.
    await $.platform.mobile.pressHome();
    await Future<void>.delayed(Duration(seconds: settings.pomodoro));
    final backgroundState = $.tester.binding.lifecycleState;

    const title = 'Pomodoro finished';
    await $.platform.mobile.openNotifications();
    final notifications = await $.platform.mobile.getNotifications();
    final isShown = notifications.any((item) => item.title == title);
    if (!isShown) {
      // An open shade would cover the permission dialog in the next tests.
      await $.platform.mobile.closeNotifications();
    }
    expect(isShown, isTrue, reason: 'the finished round is notified about');
    await $.platform.mobile.tapOnNotificationBySelector(Selector(text: title));
    // The timer needs up to two seconds to tick and switch the round.
    await $.pump(const Duration(seconds: 2));

    expect(backgroundState, AppLifecycleState.paused);
    expect($.tester.binding.lifecycleState, AppLifecycleState.resumed);
    expect(
      secondsLeft($),
      settings.shortBreak,
      reason: 'the short break is next',
    );
  });
}
