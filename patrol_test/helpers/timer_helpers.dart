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
