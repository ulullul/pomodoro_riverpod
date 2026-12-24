import 'package:patrol/patrol.dart';
import 'package:pomodorro/shared/const/app_keys.dart';

/// The time shown on the screen as `mm:ss`, in seconds.
int secondsLeft(PatrolIntegrationTester $) {
  final [minutes, seconds] = $(
    AppKeys.homeTimerTime,
  ).text!.split(':').map(int.parse).toList();
  return minutes * 60 + seconds;
}
