import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Waits until the app is in the given lifecycle [state].
///
/// Does not pump, as no frames are drawn in the background.
Future<void> waitForLifecycleState(AppLifecycleState state) async {
  final stopwatch = Stopwatch()..start();
  while (WidgetsBinding.instance.lifecycleState != state) {
    if (stopwatch.elapsed > const Duration(seconds: 10)) {
      fail(
        'The app is ${WidgetsBinding.instance.lifecycleState}, '
        'expected $state',
      );
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}
