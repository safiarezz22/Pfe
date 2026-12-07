import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:car_anomaly_prediction_system/main.dart';

void main() {
  testWidgets('ToyotaDiagnosticApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ToyotaDiagnosticApp());

    expect(find.text('Vehicle Live Monitor'), findsOneWidget);
    expect(find.byIcon(Icons.bluetooth_searching), findsOneWidget);
  });
}
