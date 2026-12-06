import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_providers.dart';
import 'features/auth/providers/auth_state.dart';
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
    });
    return widget.child;
  }
}
