enum SyncPhase { idle, syncing, success, error }

class SyncStatus {
  final SyncPhase phase;
  final DateTime? lastSyncAt;
  final String? error;

  const SyncStatus({
    this.phase = SyncPhase.idle,
    this.lastSyncAt,
    this.error,
  });

  bool get isSyncing => phase == SyncPhase.syncing;

  SyncStatus copyWith({
    SyncPhase? phase,
    DateTime? lastSyncAt,
    String? error,
  }) =>
      SyncStatus(
        phase: phase ?? this.phase,
        lastSyncAt: lastSyncAt ?? this.lastSyncAt,
        error: error,
      );
}
