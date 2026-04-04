import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stegano_ai/main.dart';

void main() {
  testWidgets('App loads login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SteganographyApp());
    await tester.pump(const Duration(milliseconds: 200));

    final hasLoginUi = find.text('Sign In').evaluate().isNotEmpty;
    final hasBootstrapLoader = find
        .byType(CircularProgressIndicator)
        .evaluate()
        .isNotEmpty;

    expect(hasLoginUi || hasBootstrapLoader, isTrue);
  });
}
