import 'package:flutter_test/flutter_test.dart';
import 'package:field_visit_tracker/models/visit.dart';

void main() {
  test('Visit survives database map round trip with sync metadata', () {
    final visit = Visit(
      id: 'visit-1',
      shopName: 'Corner Shop',
      outcome: VisitOutcome.followUpRequired,
      note: 'Call next week',
      createdAt: DateTime.utc(2026, 12, 18, 9, 15),
      syncStatus: SyncStatus.failed,
      retryCount: 2,
      lastError: 'Server unavailable',
    );

    final restored = Visit.fromMap(visit.toMap());
    expect(restored.id, visit.id);
    expect(restored.shopName, visit.shopName);
    expect(restored.outcome, visit.outcome);
    expect(restored.note, visit.note);
    expect(restored.syncStatus, visit.syncStatus);
    expect(restored.retryCount, visit.retryCount);
    expect(restored.lastError, visit.lastError);
  });
}
