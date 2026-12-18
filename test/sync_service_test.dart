import 'dart:async';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:field_visit_tracker/database/visit_database.dart';
import 'package:field_visit_tracker/models/visit.dart';
import 'package:field_visit_tracker/repositories/visit_repository.dart';
import 'package:field_visit_tracker/services/connectivity_service.dart';
import 'package:field_visit_tracker/services/fake_api_service.dart';
import 'package:field_visit_tracker/services/sync_service.dart';

void main() {
  late VisitDatabase database;
  late VisitRepository repository;

  setUpAll(sqfliteFfiInit);
  setUp(() {
    database = VisitDatabase(factory: databaseFactoryFfi, databasePath: inMemoryDatabasePath);
    repository = VisitRepository(database);
  });
  tearDown(() => database.close());

  test('failed upload stays local and retry succeeds with the same ID', () async {
    final visit = _visit();
    final api = _ControlledApi()..shouldFail = true;
    final service = _service(api, repository);
    await repository.save(visit);

    await service.syncOne(visit);
    var stored = (await repository.getTodayVisits()).single;
    expect(stored.syncStatus, SyncStatus.failed);
    expect(stored.retryCount, 1);
    expect(stored.lastError, contains('simulated failure'));

    stored = stored.copyWith(lastSyncAttempt: DateTime.now().subtract(const Duration(seconds: 40)));
    await repository.update(stored);
    api.shouldFail = false;
    await service.syncOne(stored);

    final result = (await repository.getTodayVisits()).single;
    expect(result.syncStatus, SyncStatus.synced);
    expect(result.retryCount, 2);
    expect(api.attemptedIds, [visit.id, visit.id]);
  });

  test('offline sync leaves the saved visit pending', () async {
    final visit = _visit();
    final api = _ControlledApi();
    final service = SyncService(
      repository,
      api,
      ConnectivityService(qualityReader: () async => NetworkQuality.offline),
    );
    await repository.save(visit);

    await service.syncOne(visit);

    expect((await repository.getTodayVisits()).single.syncStatus, SyncStatus.pending);
    expect(api.attemptedIds, isEmpty);
  });

  test('concurrent retries do not upload the same visit twice', () async {
    final visit = _visit();
    final api = _ControlledApi()..holdResponse = true;
    final service = _service(api, repository);
    await repository.save(visit);

    final firstAttempt = service.syncOne(visit);
    await api.started.future;
    final concurrentAttempt = service.syncOne(visit);
    await Future<void>.delayed(Duration.zero);
    api.release.complete();
    await Future.wait([firstAttempt, concurrentAttempt]);

    expect(api.attemptedIds, [visit.id]);
    expect((await repository.getTodayVisits()).single.syncStatus, SyncStatus.synced);
  });
}

SyncService _service(_ControlledApi api, VisitRepository repository) => SyncService(
      repository,
      api,
      ConnectivityService(qualityReader: () async => NetworkQuality.strong),
    );

Visit _visit() => Visit(
      id: 'stable-visit-id',
      shopName: 'Corner Shop',
      outcome: VisitOutcome.saleCompleted,
      createdAt: DateTime.now(),
    );

class _ControlledApi extends FakeApiService {
  _ControlledApi() : super(random: Random(1));

  bool shouldFail = false;
  bool holdResponse = false;
  final attemptedIds = <String>[];
  final started = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> uploadVisit(Visit visit) async {
    attemptedIds.add(visit.id);
    if (!started.isCompleted) started.complete();
    if (holdResponse) await release.future;
    if (shouldFail) throw StateError('simulated failure');
  }
}
