# Prompt:
Напиши Patrol-тест для сценарію нижче і доведи його до зеленого,
запускаючи через Patrol MCP на емуляторі.

Сценарій: Користувач змінює тривалість pomodoro в налаштуваннях
і застосовує. Таймер на екрані показує нову тривалість.

Застосунок запускай через bootstrap() з lib/bootstrap.dart.
Логіку застосунку не змінюй.

Наприкінці напиши: скільки разів запускав тест, які файли змінив
поза текою тестів і чи є щось, у чому ти не впевнений.


# Result:

**Тест `patrol_test/pomodoro_duration_test.dart` червоний, бо знайшов помилку в
застосунку.** До зеленого не довів: для цього треба змінити логіку застосунку, а це
заборонено умовою. Послаблювати перевірку не став.

## Що перевіряє тест

Відкриває налаштування, вводить 10 хвилин для pomodoro, натискає «Apply» і очікує на
екрані 10:00.

Результат: `Expected: <600>, Actual: <1500>` – на екрані лишається 25:00.

## Помилка в застосунку

`lib/src/pages/settings/settings_dialog.dart`, метод `onApply()`:

```dart
ref.read(timerSettingsNotifierProvider.notifier).setTimerSettings(_timerSettings);
final timerSettingsChanged =
    _timerSettings != ref.read(timerSettingsNotifierProvider);
if (timerSettingsChanged) ref.invalidate(timerNotifierProvider);
```

Порівняння стоїть після збереження, тож нові налаштування порівнюються самі з собою.
`timerSettingsChanged` завжди `false`, і таймер не оновлюється.

Що це підтверджує (емулятор, Android 15, API 35):

- нове значення збереглося: у `shared_preferences` записано `"pomodoro":600`;
- після «Apply» на екрані 25:00;
- після ручного натискання «Restart timer» на екрані 10:00.

Пропоноване виправлення (**не застосоване й не перевірене**) – порівнювати до
збереження:

```dart
final timerSettingsChanged =
    _timerSettings != ref.read(timerSettingsNotifierProvider);
ref.read(timerSettingsNotifierProvider.notifier).setTimerSettings(_timerSettings);
if (timerSettingsChanged) ref.invalidate(timerNotifierProvider);
```

## Скільки разів запускав тест

1 раз через Patrol MCP, на чистому встановленні: червоний. Повторно не запускав:
причина видна в коді й підтверджена вручну.

Наявні тести (`flutter test`, 32) проходять, `flutter analyze` – без зауважень.

## Файли, змінені поза текою тестів

Лише ключі для пошуку віджетів, логіка не змінена:

- `lib/shared/const/app_keys.dart` – три нові ключі.
- `lib/src/pages/home/widgets/settings_button.dart` – ключ кнопки налаштувань.
- `lib/src/pages/settings/settings_dialog.dart` – ключ кнопки «Apply».
- `lib/src/pages/settings/widgets/time_section/time_section_container.dart` – ключ поля
  pomodoro (у мобільній і планшетній версіях).
- `runs/run-5.md` – цей звіт.

## У чому не впевнений

- **Чи стане тест зеленим після виправлення.** Очікую, що так, але не перевіряв.
- **Що має бути, якщо таймер уже йде.** Із виправленням «Apply» скине запущений таймер,
  коли змінено будь-яку тривалість, навіть перерви. Чи це бажано, вирішувати вам.
- **Поки помилка є, `patrol test` для всього набору падатиме** на цьому тесті.
- **Текст вводиться засобами Flutter**, а не через системну клавіатуру. Планшетну
  версію та iOS не перевіряв.
