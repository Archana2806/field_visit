import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:field_visit_tracker/database/visit_database.dart';
import 'package:field_visit_tracker/models/visit.dart';
import 'package:field_visit_tracker/repositories/visit_repository.dart';

void main() {
  late VisitDatabase database;
  late VisitRepository repository;

  setUpAll(sqfliteFfiInit);
  setUp(() {
    database = VisitDatabase(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    repository = VisitRepository(database);
  });
  tearDown(() => database.close());

  test('saves visits locally and returns newest first', () async {
    final now = DateTime.now();
    final earlier = _visit(id: 'earlier', createdAt: now.subtract(const Duration(minutes: 5)));
    final newer = _visit(id: 'newer', createdAt: now);

    await repository.save(earlier);
    await repository.save(newer);

    final visits = await repository.getTodayVisits();
    expect(visits.map((visit) => visit.id), ['newer', 'earlier']);
    expect(visits.last.syncStatus, SyncStatus.pending);
  });

  test('recovers interrupted syncing records into pending queue', () async {
    await repository.save(_visit(id: 'interrupted', status: SyncStatus.syncing));

    await repository.recoverInterruptedSyncs();

    final queued = await repository.getUnfinishedVisits();
    expect(queued.single.id, 'interrupted');
    expect(queued.single.syncStatus, SyncStatus.pending);
  });
}

Visit _visit({String id = 'visit', DateTime? createdAt, SyncStatus status = SyncStatus.pending}) => Visit(
      id: id,
      shopName: 'Corner Shop',
      outcome: VisitOutcome.interested,
      createdAt: createdAt ?? DateTime.now(),
      syncStatus: status,
    );
