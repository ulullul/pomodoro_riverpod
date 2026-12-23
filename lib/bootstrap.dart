import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'src/data/data_sources/notifications/notifications_data_source_impl.dart';
import 'src/data/data_sources/notifications/notifications_data_source_provider.dart';
import 'src/providers/shared_preferences_provider.dart';

/// Initializes the dependencies and runs the app.
///
/// [overrides] are added to the root [ProviderScope]. They must not contain
/// `sharedPreferencesProvider` and `notificationsDataSourceProvider`, as these
/// are already overridden here and a provider cannot be overridden twice.
Future<void> bootstrap({List<Override> overrides = const []}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final sharedPreferences = await SharedPreferences.getInstance();
  final notificationsDataSource = NotificationsDataSourceImpl();
  await notificationsDataSource.init();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        notificationsDataSourceProvider.overrideWithValue(
          notificationsDataSource,
        ),
        ...overrides,
      ],
      child: const MyApp(),
    ),
  );
}
