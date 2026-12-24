import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/src/pages/home/widgets/settings_button.dart';
import 'package:pomodorro/src/pages/settings/settings_dialog.dart';
import 'package:pomodorro/src/pages/settings/widgets/time_section/time_section_item.dart';

import 'helpers/timer_helpers.dart';

void main() {
  patrolTest('Timer shows the new pomodoro duration after applying it', (
    $,
  ) async {
    await bootstrap();
    await $('START').waitUntilVisible();
    // The settings are saved on the device, so the previous run in the same
    // Patrol session could have already set one of these durations.
    final newMinutes = secondsOnScreen($) == 10 * 60 ? 20 : 10;

    await $(SettingsButton).tap();
    await $(
      TimeSectionItem,
    ).containing('pomodoro').$(TextField).enterText('$newMinutes');
    await $('Apply').tap();

    expect($(SettingsDialog), findsNothing);
    expect(
      secondsOnScreen($),
      newMinutes * 60,
      reason: 'The timer does not show the applied duration',
    );
  });
}
