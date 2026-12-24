import 'package:flutter_test/flutter_test.dart' show expect;
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/shared/const/app_keys.dart';

import 'helpers/seconds_left.dart';

void main() {
  patrolTest('Timer shows the pomodoro duration applied in the settings', (
    $,
  ) async {
    // Differs from the default of 25 minutes.
    const newMinutes = 10;

    await bootstrap();

    await $(AppKeys.settingsButton).tap();
    await $(AppKeys.settingsPomodoroInput).enterText('$newMinutes');
    await $(AppKeys.settingsApplyButton).tap();

    await $(AppKeys.homeTimerTime).waitUntilVisible();
    expect(
      secondsLeft($),
      newMinutes * 60,
      reason: 'the timer shows the applied duration',
    );
  });
}
