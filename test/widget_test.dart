import 'package:flutter_test/flutter_test.dart';

import 'package:justry/main.dart';

void main() {
  testWidgets('Entry screen transitions to auth screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const XShowroomApp());
    expect(find.byType(EntryScreen), findsOneWidget);

    // Advance past intro animation (2600ms) + hold (550ms) + fade route (520ms).
    await tester.pump(const Duration(milliseconds: 2700));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Log In'), findsWidgets);
    expect(find.text('Sign Up'), findsOneWidget);
  });
}
