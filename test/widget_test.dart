import 'package:flutter/material.dart';
import 'package:finara/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FinaraApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
