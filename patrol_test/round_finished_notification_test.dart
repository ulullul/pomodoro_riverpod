import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/src/data/data_sources/timer_settings/timer_settings_data_source_provider.dart';
import 'package:pomodorro/src/data/models/timer_settings.dart';

import '../test/helpers/fake_timer_settings_data_source.dart';
import 'helpers/lifecycle_helpers.dart';
import 'helpers/timer_helpers.dart';

void main() {
  const title = 'Pomodoro finished';
  const body = 'Time to take a break.';
  // The pomodoro is long enough to answer the permission dialog and to leave
  // the app before it ends. All the rounds differ, so the time on the screen
  // tells which one is shown.
  final timerSettings = TimerSettings(
    pomodoro: 15,
    shortBreak: 7 * 60,
    longBreak: 20 * 60,
  );

  patrolTest('Tap on the notification opens the app on the next round', (
    $,
  ) async {
    // If the test fails halfway, the notification and the open shade would break
    // the next tests: the shade covers the permission dialog.
    addTearDown(() async {
      await FlutterLocalNotificationsPlugin().cancelAll();
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        await $.platform.mobile.closeNotifications();
        await $.platform.mobile.openApp();
      }
    });

    await bootstrap(
      overrides: [
        timerSettingsDataSourceProvider.overrideWithValue(
          FakeTimerSettingsDataSource(timerSettings),
        ),
      ],
    );
    await $('START').waitUntilVisible();
    expect(secondsOnScreen($), timerSettings.pomodoro);
    await startTimer($);

    await $.platform.mobile.pressHome();
    await waitForLifecycleState(AppLifecycleState.paused);
    await $.platform.mobile.openNotifications();
    expect(
      await _notificationBodies($, title),
      isEmpty,
      reason: 'The notification is shown before the end of the round',
    );

    await _waitForNotification($, title);
    expect(await _notificationBodies($, title), [body]);
    expect(
      WidgetsBinding.instance.lifecycleState,
      AppLifecycleState.paused,
      reason: 'The app has to stay in the background until the tap',
    );

    await $.platform.android.tapOnNotificationBySelector(
      AndroidSelector(text: title),
    );

    await waitForLifecycleState(AppLifecycleState.resumed);
    await $('START').waitUntilVisible();
    expect(secondsOnScreen($), timerSettings.shortBreak);
  });
}

/// The texts of the notifications with [title]. The shade has to be open.
Future<List<String>> _notificationBodies(
  PatrolIntegrationTester $,
  String title,
) async {
  final notifications = await $.platform.mobile.getNotifications();
  return [
    for (final notification in notifications)
      if (notification.title == title) notification.content,
  ];
}

Future<void> _waitForNotification(
  PatrolIntegrationTester $,
  String title,
) async {
  final stopwatch = Stopwatch()..start();
  while ((await _notificationBodies($, title)).isEmpty) {
    if (stopwatch.elapsed > const Duration(seconds: 30)) {
      fail('No notification "$title" in the shade');
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
}
