// test/widget_test.dart
//
// Basic widget test untuk aplikasi SIPADI

import 'package:flutter_test/flutter_test.dart';

import 'package:sipadi/main.dart';

void main() {
  testWidgets('SIPADI app loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify app loads with SIPADI title
    expect(find.text('SIPADI'), findsWidgets);
  });
}
