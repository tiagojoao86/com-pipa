import '../../data/sync_service.dart' show LinkPlan;

enum SyncPhase { idle, syncing, success, error }

class SyncStatus {
  final SyncPhase phase;
  final DateTime? lastSyncAt;
  final String? error;

  /// Alterações locais ainda não enviadas.
  final int pending;

  /// Alterações recusadas pelo servidor no último sync (ex.: sem permissão).
  final int rejected;

  /// Aguardando o usuário decidir o que fazer com as pranchas locais que não
  /// são da conta que entrou. Enquanto isso, nada é sincronizado.
  final LinkPlan? linkPlan;

  const SyncStatus({
    this.phase = SyncPhase.idle,
    this.lastSyncAt,
    this.error,
    this.pending = 0,
    this.rejected = 0,
    this.linkPlan,
  });

  bool get isSyncing => phase == SyncPhase.syncing;

  static const _keep = Object();

  SyncStatus copyWith({
    SyncPhase? phase,
    DateTime? lastSyncAt,
    Object? error = _keep,
    int? pending,
    int? rejected,
    Object? linkPlan = _keep,
  }) => SyncStatus(
    phase: phase ?? this.phase,
    lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    error: identical(error, _keep) ? this.error : error as String?,
    pending: pending ?? this.pending,
    rejected: rejected ?? this.rejected,
    linkPlan: identical(linkPlan, _keep)
        ? this.linkPlan
        : linkPlan as LinkPlan?,
  );
}
