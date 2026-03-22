// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zigarren_app/main.dart';

void main() {
  testWidgets('ZigarrenApp smoke test', (WidgetTester tester) async {
    // Mock SharedPreferences to prevent errors in test environment
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(const ZigarrenApp());

    // The app shows a loading indicator initially.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Advance the timer to skip the loading delay (500ms in the app code).
    await tester.pump(const Duration(milliseconds: 501));

    // Pump one more time to rebuild the widget after the delay.
    await tester.pump();

    // Now, the main screen (CigarListScreen) should be displayed.
    expect(find.byType(CigarListScreen), findsOneWidget);

    // Verify that the search bar is present.
    expect(find.widgetWithText(TextField, 'Suchen'), findsOneWidget);

    // Verify that the floating action button with the add icon is present.
    expect(find.widgetWithIcon(FloatingActionButton, Icons.add), findsOneWidget);
  });
}
