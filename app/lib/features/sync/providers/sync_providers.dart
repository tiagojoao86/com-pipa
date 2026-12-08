import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/images/image_providers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/platform.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../features/auth/providers/auth_state.dart';
import '../../../features/board/board_providers.dart';
import '../../../features/board/starter_board.dart';
import '../../../features/player/providers/player_providers.dart';
import '../data/sync_service.dart';
import '../domain/entities/sync_status.dart';

const _kLastSyncKey = 'last_sync_at';

/// Espera após uma edição local antes de enviar (agrupa edições seguidas).
const _kPushDelay = Duration(seconds: 3);

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService(
    ref.watch(appDatabaseProvider),
    ref.watch(apiClientProvider),
    ref.watch(userImageStoreProvider),
    createStarter: () => createStarterBoard(ref.read(boardRepositoryProvider)),
  );
});

final syncNotifierProvider = NotifierProvider<SyncNotifier, SyncStatus>(
  SyncNotifier.new,
);

class SyncNotifier extends Notifier<SyncStatus> {
  Timer? _debounce;
  bool _runAgain = false;

  /// Portal: já houve um sync completo desde que o app abriu.
  bool _started = false;

  @override
  SyncStatus build() {
    ref.onDispose(() => _debounce?.cancel());
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_kLastSyncKey);
    final lastSync = raw != null ? DateTime.tryParse(raw) : null;
    Future.microtask(_refreshPending);
    return SyncStatus(lastSyncAt: lastSync);
  }

  bool get _enabled =>
      ref.read(apiConfiguredProvider) &&
      ref.read(authStateProvider) is AuthAuthenticated;

  /// Chamado a cada edição local: envia alguns segundos depois.
  void scheduleSync() {
    _refreshPending();
    if (!_enabled) return;
    _debounce?.cancel();
    _debounce = Timer(_kPushDelay, sync);
  }

  /// Push + pull. Se já houver um sync rodando, roda de novo ao terminar.
  ///
  /// [importLocal]: resposta à pergunta sobre as pranchas locais
  /// ([SyncStatus.linkPlan]); ver [resolveLink].
  Future<void> sync({bool? importLocal}) async {
    if (!_enabled) return;
    _debounce?.cancel();
    if (state.isSyncing) {
      _runAgain = true;
      return;
    }
    // Esperando a decisão do usuário: só segue com a resposta
    if (state.linkPlan != null && importLocal == null) return;
    final userId = ref.read(tokenStoreProvider).session?.userId;
    if (userId == null) return;

    state = state.copyWith(phase: SyncPhase.syncing, error: null);
    try {
      final report = await ref
          .read(syncServiceProvider)
          .sync(userId, importLocal: importLocal);
      if (report.needsDecision != null) {
        state = state.copyWith(
          phase: SyncPhase.idle,
          linkPlan: report.needsDecision,
        );
        _runAgain = false;
        return;
      }
      final now = DateTime.now();
      await ref
          .read(sharedPreferencesProvider)
          .setString(_kLastSyncKey, now.toIso8601String());
      state = SyncStatus(
        phase: SyncPhase.success,
        lastSyncAt: now,
        pending: await ref.read(syncServiceProvider).pendingCount(),
        rejected: report.rejected,
      );
      final player = ref.read(playerNotifierProvider.notifier);
      if (kInPortal && !_started) {
        // Primeiro sync: no portal o player esperava por ele para abrir
        _started = true;
        await player.start();
      } else if (report.linked || report.received > 0 || report.rejected > 0) {
        await player.reloadBoards();
      }
    } on ApiException catch (e) {
      state = state.copyWith(
        phase: SyncPhase.error,
        error: e.isNetwork
            ? '${e.message} As alterações ficam guardadas no tablet e serão enviadas depois.'
            : e.message,
      );
    } catch (e) {
      state = state.copyWith(phase: SyncPhase.error, error: 'Erro no sync: $e');
    }

    if (_runAgain) {
      _runAgain = false;
      await sync();
    }
  }

  /// O usuário escolheu importar ([importLocal] true) ou remover as pranchas
  /// locais que não são da conta.
  Future<void> resolveLink({required bool importLocal}) async {
    state = state.copyWith(linkPlan: null);
    await sync(importLocal: importLocal);
  }

  /// Saiu da conta (ou ela expirou): esquece uma pergunta pendente.
  void reset() {
    _debounce?.cancel();
    state = state.copyWith(phase: SyncPhase.idle, linkPlan: null, error: null);
  }

  /// Sai de uma prancha compartilhada (precisa de conexão).
  Future<void> leaveBoard(String boardId) async {
    await ref.read(syncServiceProvider).leaveBoard(boardId);
    await ref.read(playerNotifierProvider.notifier).reloadBoards();
  }

  Future<void> _refreshPending() async {
    final pending = await ref.read(syncServiceProvider).pendingCount();
    if (pending != state.pending) state = state.copyWith(pending: pending);
  }
}
