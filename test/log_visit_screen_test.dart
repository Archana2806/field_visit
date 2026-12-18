import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:field_visit_tracker/screens/log_visit/log_visit_screen.dart';

void main() {
  testWidgets('log form requires a shop name before saving', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LogVisitScreen()));

    await tester.scrollUntilVisible(
      find.text('Save visit'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();

    expect(find.text('Shop name is required'), findsOneWidget);
  });
}
