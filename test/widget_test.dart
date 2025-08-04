// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:zencodetest/main.dart';
import 'package:zencodetest/providers/theme_provider.dart';

void main() {
  testWidgets('Document vault app smoke test', (WidgetTester tester) async {
    // Build our app with the provider and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => ThemeProvider(),
        child: const DocumentVaultApp(),
      ),
    );

    // Pump a few frames to let the app initialize
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Verify that the app loads with the document vault title.
    expect(find.text('Document Vault'), findsOneWidget);
    
    // Verify that the add button is present.
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
