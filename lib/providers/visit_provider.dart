import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/visit.dart';
import '../repositories/visit_repository.dart';
import '../services/connectivity_service.dart';
import '../services/sync_service.dart';

class VisitProvider extends ChangeNotifier {
  VisitProvider(this._repository, this._sync, this._connectivity) {
    _onlineSubscription = _connectivity.qualityChanges.listen((quality) {
      _networkCheckVersion++;
      _networkQuality = quality;
      notifyListeners();
      if (quality != NetworkQuality.offline) syncAll();
    });
    _refreshOnline();
    _initialize();
  }

  final VisitRepository _repository;
  final SyncService _sync;
  final ConnectivityService _connectivity;
  StreamSubscription<NetworkQuality>? _onlineSubscription;
  int _networkCheckVersion = 0;
  List<Visit> _visits = [];
  NetworkQuality _networkQuality = NetworkQuality.offline;
  bool _loading = true;
  String? _error;

  List<Visit> get visits => _visits;
  NetworkQuality get networkQuality => _networkQuality;
  bool get isOnline => _networkQuality != NetworkQuality.offline;
  bool get isLoading => _loading;
  String? get error => _error;
  int get syncedCount => _visits.where((v) => v.syncStatus == SyncStatus.synced).length;
  int get pendingCount => _visits.where((v) => v.syncStatus == SyncStatus.pending || v.syncStatus == SyncStatus.syncing).length;
  int get failedCount => _visits.where((v) => v.syncStatus == SyncStatus.failed).length;

  Future<void> _refreshOnline() async {
    final versionBeforeCheck = _networkCheckVersion;
    final quality = await _connectivity.quality;
    if (versionBeforeCheck != _networkCheckVersion) return;
    _networkQuality = quality;
    notifyListeners();
  }

  Future<void> _initialize() async {
    try {
      await _repository.recoverInterruptedSyncs();
    } catch (_) {
      // refresh() reports database initialization failures to the UI.
    }
    await refresh();
  }

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _visits = await _repository.getTodayVisits();
    } catch (error) {
      _error = error.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> addVisit({required String shopName, required VisitOutcome outcome, String? note}) async {
    final visit = Visit(
      id: const Uuid().v4(),
      shopName: shopName.trim(),
      outcome: outcome,
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      createdAt: DateTime.now(),
    );
    await _repository.save(visit);
    await refresh();
    if (isOnline) unawaited(_sync.syncOne(visit).then((_) => refresh()));
  }

  Future<void> retry(Visit visit) async {
    await _sync.syncOne(visit);
    await refresh();
  }

  Future<void> syncAll() async {
    await _sync.syncAll();
    await refresh();
  }

  @override
  void dispose() {
    _onlineSubscription?.cancel();
    super.dispose();
  }
}
