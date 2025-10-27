// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';

import 'package:cotufa_crm/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CotufaCrmApp());

    // Verify that the login screen is shown (app title should be visible)
    expect(find.text('Cotufa CRM'), findsOneWidget);
  });
}
