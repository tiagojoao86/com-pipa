import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/sync/domain/entities/sync_status.dart';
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

/// Dispara pull ao abrir e push ao fechar, se Supabase estiver configurado.
class _SyncLifecycle extends ConsumerStatefulWidget {
  final Widget child;
  const _SyncLifecycle({required this.child});

  @override
  ConsumerState<_SyncLifecycle> createState() => _SyncLifecycleState();
}

class _SyncLifecycleState extends ConsumerState<_SyncLifecycle>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Pull inicial ao abrir o app
    WidgetsBinding.instance.addPostFrameCallback((_) => _pullIfReady());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _pushIfReady();
    } else if (state == AppLifecycleState.resumed) {
      _pullIfReady();
    }
  }

  bool get _ready {
    if (!ref.read(supabaseConfiguredProvider)) return false;
    return ref.read(syncNotifierProvider).phase != SyncPhase.syncing;
  }

  void _pullIfReady() {
    if (_ready) ref.read(syncNotifierProvider.notifier).pull();
  }

  void _pushIfReady() {
    if (_ready) ref.read(syncNotifierProvider.notifier).push();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
