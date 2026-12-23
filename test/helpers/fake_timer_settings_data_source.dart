import 'package:pomodorro/src/data/data_sources/timer_settings/timer_settings_data_source.dart';
import 'package:pomodorro/src/data/models/timer_settings.dart';

class FakeTimerSettingsDataSource implements TimerSettingsDataSource {
  TimerSettings _timerSettings;

  FakeTimerSettingsDataSource(this._timerSettings);

  @override
  TimerSettings getTimerSettings() => _timerSettings;

  @override
  Future<void> setTimerSettings(TimerSettings timerSettings) async {
    _timerSettings = timerSettings;
  }
}
