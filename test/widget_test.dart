import 'package:flutter_test/flutter_test.dart';

import 'package:stegano_ai/main.dart';

void main() {
  testWidgets('App loads dashboard shell', (WidgetTester tester) async {
    await tester.pumpWidget(const SteganographyApp());
    await tester.pumpAndSettle();

    expect(find.text('Hello, User!'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Encode'), findsWidgets);
  });
}
