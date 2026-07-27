import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:echolens/main.dart';

void main() {
  testWidgets('EchoLens app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EchoLensApp());
    await tester.pump();
    // Just verify the app builds without crashing
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}