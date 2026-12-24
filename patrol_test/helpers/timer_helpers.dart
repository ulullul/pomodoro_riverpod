import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:pomodorro/src/pages/home/widgets/timer/home_timer.dart';

/// The time shown by the timer, `mm:ss`, in seconds.
int secondsOnScreen(PatrolIntegrationTester $) {
  final text = $(HomeTimer).$(RegExp(r'^\d{2}:\d{2}$')).text!;
  final [minutes, seconds] = text.split(':').map(int.parse).toList();
  return minutes * 60 + seconds;
}

Future<void> waitUntilTimeIsBelow(
  PatrolIntegrationTester $,
  int seconds,
) async {
  final stopwatch = Stopwatch()..start();
  while (secondsOnScreen($) >= seconds) {
    if (stopwatch.elapsed > const Duration(seconds: 5)) {
      fail('The time is ${secondsOnScreen($)} s, expected below $seconds s');
    }
    await $.pump(const Duration(milliseconds: 100));
  }
}

/// Taps the start button and grants the notification permission if the system
/// asks for it. It asks on the first start only.
Future<void> startTimer(PatrolIntegrationTester $) async {
  await $('START').tap();
  if (await $.platform.mobile.isPermissionDialogVisible(
    timeout: const Duration(seconds: 3),
  )) {
    await $.platform.mobile.grantPermissionWhenInUse();
  }
  await $('PAUSE').waitUntilVisible();
}
