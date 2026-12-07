import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/platform.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/web/portal_bridge.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/auth/providers/auth_state.dart';
import 'features/player/providers/player_providers.dart';
import 'features/sync/data/sync_service.dart' show LinkPlan;
import 'features/sync/providers/sync_providers.dart';

class PipaApp extends ConsumerWidget {
  const PipaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'PIPA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      builder: (context, child) => _SyncLifecycle(child: child!),
    );
  }
}

/// Sync automático: ao abrir, ao entrar na conta, ao voltar para o app,
/// a cada minuto com o app aberto e ao sair dele (envia o que ficou pendente).
class _SyncLifecycle extends ConsumerStatefulWidget {
  final Widget child;
  const _SyncLifecycle({required this.child});

  @override
  ConsumerState<_SyncLifecycle> createState() => _SyncLifecycleState();
}

class _SyncLifecycleState extends ConsumerState<_SyncLifecycle>
    with WidgetsBindingObserver {
  static const _interval = Duration(minutes: 1);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
    _startTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _sync();
        _startTimer();
      case AppLifecycleState.paused:
        _timer?.cancel();
        _sync();
      default:
        break;
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(_interval, (_) => _sync());
  }

  void _sync() => ref.read(syncNotifierProvider.notifier).sync();

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (prev, next) {
      if (next is AuthAuthenticated && prev is! AuthAuthenticated) _sync();
      if (next is AuthGuest && prev is! AuthGuest) {
        ref.read(syncNotifierProvider.notifier).reset();
        // Saiu da conta: papéis mudaram (tudo editável) e, se não sobrou
        // nada, entra a prancha inicial
        ref.read(playerNotifierProvider.notifier).reloadBoards();
      }
    });
    ref.listen(syncNotifierProvider.select((s) => s.linkPlan), (_, plan) {
      if (plan != null) _askLink(plan);
    });
    if (kInPortal) {
      // O portal mostra o nome da prancha no título: avisa quando muda
      ref.listen(
        playerNotifierProvider.select(
          (s) => s.board == null ? null : (s.board!.id, s.board!.title),
        ),
        (_, board) {
          if (board != null) {
            notifyPortal({'tipo': 'prancha', 'id': board.$1, 'titulo': board.$2});
          }
        },
      );
    }
    return widget.child;
  }

  /// Pranchas locais que não são da conta que entrou: importar ou remover.
  Future<void> _askLink(LinkPlan plan) async {
    final navContext = ref
        .read(appRouterProvider)
        .routerDelegate
        .navigatorKey
        .currentContext;
    if (navContext == null) return;
    final n = plan.count;
    final shown = plan.titles.take(5).toList();
    final importLocal = await showDialog<bool>(
      context: navContext,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Pranchas deste tablet'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              n == 1
                  ? 'Existe 1 prancha neste tablet que não está vinculada à sua '
                        'conta. Deseja importá-la para a sua conta ou removê-la '
                        'do tablet?'
                  : 'Existem $n pranchas neste tablet que não estão vinculadas '
                        'à sua conta. Deseja importá-las para a sua conta ou '
                        'removê-las do tablet?',
            ),
            const SizedBox(height: 12),
            for (final t in shown) Text('•  $t'),
            if (n > shown.length) Text('•  e mais ${n - shown.length}'),
            if (plan.localOnly > 0) ...[
              const SizedBox(height: 12),
              Text(
                plan.localOnly == 1
                    ? '1 delas existe só neste tablet e será perdida se for removida.'
                    : '${plan.localOnly} delas existem só neste tablet e serão '
                          'perdidas se forem removidas.',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remover do tablet'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Importar para a conta'),
          ),
        ],
      ),
    );
    if (importLocal == null) return;
    await ref
        .read(syncNotifierProvider.notifier)
        .resolveLink(importLocal: importLocal);
  }
}
