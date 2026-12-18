import '../models/visit.dart';
import '../repositories/visit_repository.dart';
import 'connectivity_service.dart';
import 'fake_api_service.dart';

class SyncService {
  SyncService(this._repository, this._api, this._connectivity);
  final VisitRepository _repository;
  final FakeApiService _api;
  final ConnectivityService _connectivity;
  final Set<String> _inFlight = {};

  Future<void> syncAll() async {
    if (!await _connectivity.isOnline) return;
    for (final visit in await _repository.getUnfinishedVisits()) {
      await syncOne(visit);
    }
  }

  Future<void> syncOne(Visit visit) async {
    if (!await _connectivity.isOnline || _inFlight.contains(visit.id)) return;
    if (visit.syncStatus == SyncStatus.failed && visit.lastSyncAttempt != null) {
      final delaySeconds = _retryDelaySeconds(visit.retryCount);
      final elapsed = DateTime.now().difference(visit.lastSyncAttempt!).inSeconds;
      if (elapsed < delaySeconds) return;
    }
    _inFlight.add(visit.id);
    final attemptAt = DateTime.now();
    try {
      await _repository.update(visit.copyWith(
        syncStatus: SyncStatus.syncing,
        retryCount: visit.retryCount + 1,
        lastSyncAttempt: attemptAt,
        clearError: true,
      ));
      try {
        await _api.uploadVisit(visit);
        await _repository.update(visit.copyWith(
          syncStatus: SyncStatus.synced,
          retryCount: visit.retryCount + 1,
          lastSyncAttempt: attemptAt,
          syncedAt: DateTime.now(),
          clearError: true,
        ));
      } catch (error) {
        await _repository.update(visit.copyWith(
          syncStatus: SyncStatus.failed,
          retryCount: visit.retryCount + 1,
          lastSyncAttempt: attemptAt,
          lastError: error.toString(),
        ));
      }
    } finally {
      _inFlight.remove(visit.id);
    }
  }

  int _retryDelaySeconds(int attempts) {
    if (attempts <= 0) return 0;
    return (2 << (attempts - 1).clamp(0, 4)).clamp(2, 30);
  }
}
