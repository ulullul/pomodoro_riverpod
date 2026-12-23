import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';
import 'package:pomodorro/bootstrap.dart';
import 'package:pomodorro/src/pages/home/home_page.dart';

void main() {
  patrolTest('App starts and shows the home page', ($) async {
    await bootstrap();
    await $.pumpAndSettle();

    expect($(HomePage), findsOneWidget);
  });
}
