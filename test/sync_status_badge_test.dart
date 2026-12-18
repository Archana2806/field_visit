import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:field_visit_tracker/models/visit.dart';
import 'package:field_visit_tracker/widgets/sync_status_badge.dart';

void main() {
  testWidgets('synced status is a green safety icon without a label', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SyncStatusBadge(status: SyncStatus.synced)));

    expect(find.byIcon(Icons.verified_user_outlined), findsOneWidget);
    expect(find.text('Synced'), findsNothing);
    final icon = tester.widget<Icon>(find.byIcon(Icons.verified_user_outlined));
    expect(icon.color, const Color(0xFF2E7D5A));
  });

  testWidgets('pending is text only and failed includes its red status icon', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SyncStatusBadge(status: SyncStatus.pending)));
    expect(find.text('Pending'), findsOneWidget);
    expect(find.byType(Icon), findsNothing);

    await tester.pumpWidget(const MaterialApp(home: SyncStatusBadge(status: SyncStatus.failed)));
    expect(find.text('Failed'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });
}
