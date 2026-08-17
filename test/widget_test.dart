import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:timeflow/main.dart';

void main() {
  testWidgets('TimeFlowApp builds without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const TimeFlowApp());
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
