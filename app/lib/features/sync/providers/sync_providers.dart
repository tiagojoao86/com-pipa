import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/database_provider.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../features/player/providers/player_providers.dart';
import '../data/sync_service.dart';
import '../domain/entities/sync_status.dart';

const _kLastSyncKey = 'last_sync_at';

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    Supabase.instance.client,
    ref.watch(appDatabaseProvider),
  );
});

final syncNotifierProvider = NotifierProvider<SyncNotifier, SyncStatus>(
  SyncNotifier.new,
);

class SyncNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_kLastSyncKey);
    final lastSync = raw != null ? DateTime.tryParse(raw) : null;
    return SyncStatus(lastSyncAt: lastSync);
  }

  Future<void> sync() => _run(() async {
        final userId = _userId;
        if (userId == null) throw Exception('Usuário não autenticado');
        await ref.read(syncServiceProvider).sync(userId);
      });

  Future<void> push() => _run(() async {
        final userId = _userId;
        if (userId == null) throw Exception('Usuário não autenticado');
        await ref.read(syncServiceProvider).push(userId);
      });

  Future<void> pull() => _run(() async {
        final userId = _userId;
        if (userId == null) throw Exception('Usuário não autenticado');
        await ref.read(syncServiceProvider).pull(userId);
      });

  // ── internos ────────────────────────────────────────────────

  String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  Future<void> _run(Future<void> Function() action) async {
    if (state.isSyncing) return;
    state = state.copyWith(phase: SyncPhase.syncing, error: null);
    try {
      await action();
      final now = DateTime.now();
      await ref.read(sharedPreferencesProvider).setString(_kLastSyncKey, now.toIso8601String());
      state = SyncStatus(phase: SyncPhase.success, lastSyncAt: now);

      // Atualiza lista de pranchas remotas e recarrega o player
      ref.invalidate(remoteBoardsProvider);
      ref.read(playerNotifierProvider.notifier).reloadBoards();
    } catch (e) {
      state = state.copyWith(phase: SyncPhase.error, error: e.toString());
    }
  }
}

// ── Pranchas remotas com flag isLocal ────────────────────────

typedef RemoteBoardEntry = ({
  String id,
  String title,
  DateTime updatedAt,
  bool isLocal,
});

final remoteBoardsProvider =
    FutureProvider<List<RemoteBoardEntry>>((ref) async {
  final configured = ref.watch(supabaseConfiguredProvider);
  if (!configured) return [];
  final userId = Supabase.instance.client.auth.currentUser?.id;
  if (userId == null) return [];

  // IDs que existem localmente
  final db = ref.watch(appDatabaseProvider);
  final localRows = await db.select(db.boards).get();
  final localIds = localRows.map((r) => r.id).toSet();

  final rows = await Supabase.instance.client
      .from('boards')
      .select('id, title, updated_at')
      .order('updated_at', ascending: false) as List<dynamic>;

  return rows.cast<Map<String, dynamic>>().map((m) {
    final id = m['id'] as String;
    return (
      id: id,
      title: m['title'] as String,
      updatedAt: DateTime.parse(m['updated_at'] as String),
      isLocal: localIds.contains(id),
    );
  }).toList();
});
