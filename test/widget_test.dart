// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oku_parking_app/utils/app_strings.dart';

void main() {
  testWidgets('language toggle immediately rebuilds the active page', (
    WidgetTester tester,
  ) async {
    AppStrings.lang.value = 'en';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(
            actions: const [LanguageToggleButton(textColor: Colors.black)],
          ),
          body: LanguageAwareBuilder(
            builder: (_) => Text(AppStrings.tr('welcome')),
          ),
        ),
      ),
    );

    expect(find.text('Welcome!'), findsOneWidget);
    await tester.tap(find.text('BM'));
    await tester.pump();

    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Welcome!'), findsNothing);

    AppStrings.lang.value = 'en';
    await tester.pump();
  });
}
