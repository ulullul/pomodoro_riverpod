import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pomodorro/shared/const/pomodoro_state.dart';
import 'package:pomodorro/src/data/data_sources/notifications/notifications_data_source_provider.dart';
import 'package:pomodorro/src/data/data_sources/timer_settings/timer_settings_data_source_provider.dart';
import 'package:pomodorro/src/data/models/timer_settings.dart';
import 'package:pomodorro/src/providers/pomodoro_state_provider.dart';
import 'package:pomodorro/src/providers/shared_preferences_provider.dart';
import 'package:pomodorro/src/providers/timer/timer_notifier.dart';
import 'package:pomodorro/src/providers/timer_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_notifications_data_source.dart';
import '../helpers/fake_timer_settings_data_source.dart';

void main() {
  late SharedPreferences prefsInstance;

  // The same set of overrides as in bootstrap() plus the timer settings one.
  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefsInstance),
        notificationsDataSourceProvider.overrideWithValue(
          FakeNotificationsDataSource(),
        ),
        timerSettingsDataSourceProvider.overrideWithValue(
          FakeTimerSettingsDataSource(
            TimerSettings(pomodoro: 10, shortBreak: 5, longBreak: 7),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(timerNotifierProvider, (_, _) {});
    container.listen(timerSettingsNotifierProvider, (_, _) {});
    container.listen(pomodoroStateNotifierProvider, (_, _) {});

    return container;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'timer_settings': '{"pomodoro":60,"shortBreak":30,"longBreak":30}',
    });
    prefsInstance = await SharedPreferences.getInstance();
  });

  group('Timer settings data source override tests', () {
    test('Timer starts from the overridden pomodoro duration', () {
      final container = createContainer();

      expect(container.read(timerNotifierProvider).secondsLeft, 10);
    });

    test('Timer uses the overridden break durations', () {
      final container = createContainer();
      final pomodoroState = container.read(
        pomodoroStateNotifierProvider.notifier,
      );

      pomodoroState.state = PomodoroState.shortBreak;
      container.invalidate(timerNotifierProvider);
      expect(container.read(timerNotifierProvider).secondsLeft, 5);

      pomodoroState.state = PomodoroState.longBreak;
      container.invalidate(timerNotifierProvider);
      expect(container.read(timerNotifierProvider).secondsLeft, 7);
    });

    test('Changed settings are kept without touching shared preferences', () {
      final container = createContainer();
      final newSettings = TimerSettings(
        pomodoro: 20,
        shortBreak: 5,
        longBreak: 7,
      );

      container
          .read(timerSettingsNotifierProvider.notifier)
          .setTimerSettings(newSettings);
      container.invalidate(timerSettingsNotifierProvider);
      container.invalidate(timerNotifierProvider);

      expect(container.read(timerSettingsNotifierProvider), newSettings);
      expect(container.read(timerNotifierProvider).secondsLeft, 20);
      expect(
        prefsInstance.getString('timer_settings'),
        '{"pomodoro":60,"shortBreak":30,"longBreak":30}',
      );
    });
  });
}
