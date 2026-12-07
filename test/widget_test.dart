<<<<<<< HEAD
// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pfe_app/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
=======
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:car_anomaly_prediction_system/main.dart';

void main() {
  testWidgets('ToyotaDiagnosticApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ToyotaDiagnosticApp());

    expect(find.text('Vehicle Live Monitor'), findsOneWidget);
    expect(find.byIcon(Icons.bluetooth_searching), findsOneWidget);
>>>>>>> 0de5cb7c0770583db3c2dc807a273b22d8e46e79
  });
}
