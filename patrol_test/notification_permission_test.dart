import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';

import 'helpers/timer_helpers.dart';

void main() {
  // The order matters when the app is not reset between the tests, as in
  // `patrol develop` and Patrol MCP: Android asks again after the first denial,
  // but not after the permission is granted.
  patrolTest('Timer works when the notification permission is denied', (
    $,
  ) async {
    final initial = await _startTimerForTheFirstTime($);

    await $.platform.mobile.denyPermission();

    await _expectTimerWorks($, startedFrom: initial);
    expect(await _areNotificationsEnabled(), isFalse);
  });

  patrolTest('Timer works when the notification permission is granted', (
    $,
  ) async {
    final initial = await _startTimerForTheFirstTime($);

    await $.platform.mobile.grantPermissionWhenInUse();

    await _expectTimerWorks($, startedFrom: initial);
    expect(await _areNotificationsEnabled(), isTrue);
  });
}

/// Starts the timer, checks that the system asks for the permission and leaves
/// the dialog open. Returns the time shown before the start.
Future<int> _startTimerForTheFirstTime(PatrolIntegrationTester $) async {
  await bootstrap();
  await $('START').waitUntilVisible();
  final initial = secondsOnScreen($);

  await $('START').tap();
  expect(
    await $.platform.mobile.isPermissionDialogVisible(
      timeout: const Duration(seconds: 5),
    ),
    isTrue,
    reason:
        'No permission dialog. If the permission is already granted, reset the '
        'app: quit the Patrol session and start a new one',
  );
  return initial;
}

/// Checks that the timer counts down and reacts to a tap.
Future<void> _expectTimerWorks(
  PatrolIntegrationTester $, {
  required int startedFrom,
}) async {
  await $('PAUSE').waitUntilVisible();
  await waitUntilTimeIsBelow($, startedFrom);
  // The time could change while the dialog was open, so wait for one more tick.
  await waitUntilTimeIsBelow($, secondsOnScreen($));

  // Also cancels the notification, so it does not stay on the device.
  await $('PAUSE').tap();
  await $('RESUME').waitUntilVisible();
}

Future<bool?> _areNotificationsEnabled() async =>
    FlutterLocalNotificationsPlugin()
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.areNotificationsEnabled();
