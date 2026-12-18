enum VisitOutcome {
  interested('Interested'),
  notInterested('Not interested'),
  followUpRequired('Follow-up required'),
  saleCompleted('Sale completed'),
  shopClosed('Shop closed'),
  other('Other');

  const VisitOutcome(this.label);
  final String label;

  String get value => name;

  static VisitOutcome fromValue(String value) => VisitOutcome.values.firstWhere(
        (outcome) => outcome.name == value,
        orElse: () => VisitOutcome.other,
      );
}

enum SyncStatus { pending, syncing, synced, failed }

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.createdAt,
    this.note,
    this.syncStatus = SyncStatus.pending,
    this.retryCount = 0,
    this.lastSyncAttempt,
    this.syncedAt,
    this.lastError,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String? note;
  final DateTime createdAt;
  final SyncStatus syncStatus;
  final int retryCount;
  final DateTime? lastSyncAttempt;
  final DateTime? syncedAt;
  final String? lastError;

  Map<String, Object?> toMap() => {
        'id': id,
        'shop_name': shopName,
        'outcome': outcome.value,
        'note': note,
        'created_at': createdAt.toUtc().toIso8601String(),
        'sync_status': syncStatus.name,
        'retry_count': retryCount,
        'last_sync_attempt': lastSyncAttempt?.toUtc().toIso8601String(),
        'synced_at': syncedAt?.toUtc().toIso8601String(),
        'last_error': lastError,
      };

  factory Visit.fromMap(Map<String, Object?> map) => Visit(
        id: map['id']! as String,
        shopName: map['shop_name']! as String,
        outcome: VisitOutcome.fromValue(map['outcome']! as String),
        note: map['note'] as String?,
        createdAt: DateTime.parse(map['created_at']! as String).toLocal(),
        syncStatus: SyncStatus.values.firstWhere(
          (status) => status.name == map['sync_status'],
          orElse: () => SyncStatus.pending,
        ),
        retryCount: map['retry_count'] as int? ?? 0,
        lastSyncAttempt: map['last_sync_attempt'] == null
            ? null
            : DateTime.parse(map['last_sync_attempt']! as String).toLocal(),
        syncedAt: map['synced_at'] == null
            ? null
            : DateTime.parse(map['synced_at']! as String).toLocal(),
        lastError: map['last_error'] as String?,
      );

  Visit copyWith({
    SyncStatus? syncStatus,
    int? retryCount,
    DateTime? lastSyncAttempt,
    DateTime? syncedAt,
    String? lastError,
    bool clearError = false,
  }) =>
      Visit(
        id: id,
        shopName: shopName,
        outcome: outcome,
        note: note,
        createdAt: createdAt,
        syncStatus: syncStatus ?? this.syncStatus,
        retryCount: retryCount ?? this.retryCount,
        lastSyncAttempt: lastSyncAttempt ?? this.lastSyncAttempt,
        syncedAt: syncedAt ?? this.syncedAt,
        lastError: clearError ? null : lastError ?? this.lastError,
      );
}
