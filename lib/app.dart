import 'package:flutter/material.dart';
import 'package:pomodorro/shared/theme/theme.dart';
import 'package:pomodorro/src/pages/home/home_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pomodoro Timer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.darkBlue,
      ),
      home: const HomePage(),
    );
  }
}
