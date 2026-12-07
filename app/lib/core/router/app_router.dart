import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/nickname_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/welcome_page.dart';
import '../../features/auth/providers/auth_providers.dart';
import '../../features/editor/presentation/pages/editor_page.dart';
import '../../features/player/presentation/pages/player_page.dart';
import '../platform.dart';
import '../web/portal_session_ended_page.dart';

// Notifica o GoRouter sempre que o estado de auth mudar
class _RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  _RouterNotifier(this._ref) {
    _ref.listen(authStateProvider, (_, _) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final auth = _ref.read(authStateProvider);
    final location = state.matchedLocation;
    final onAuth = location.startsWith('/auth');

    // No portal não há telas de conta do app: sem sessão, só o aviso
    if (kInPortal) {
      final ended = auth.maybeWhen(
        authenticated: (_, _) => false,
        loading: () => false,
        orElse: () => true,
      );
      if (ended) return location == '/portal/sessao' ? null : '/portal/sessao';
      return location == '/portal/sessao' || onAuth ? '/player' : null;
    }

    return auth.when(
      loading: () => null,
      unauthenticated: () => onAuth ? null : '/auth/welcome',
      // Sem conta: usa o app e pode ir às telas de entrar/criar conta
      guest: () => location == '/auth/welcome' ? '/player' : null,
      needsNickname: (_) =>
          location == '/auth/nickname' ? null : '/auth/nickname',
      authenticated: (_, _) => onAuth ? '/player' : null,
    );
  }
}

final _routerNotifierProvider =
    ChangeNotifierProvider<_RouterNotifier>((ref) => _RouterNotifier(ref));

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(_routerNotifierProvider);
  return GoRouter(
    initialLocation: '/player',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(
        path: '/player',
        builder: (_, _) => const PlayerPage(),
      ),
      GoRoute(
        path: '/editor',
        builder: (_, _) => const EditorPage(),
      ),
      GoRoute(
        path: '/auth/welcome',
        builder: (_, _) => const WelcomePage(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (_, _) => const RegisterPage(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (_, _) => const LoginPage(),
      ),
      GoRoute(
        path: '/auth/nickname',
        builder: (_, _) => const NicknamePage(),
      ),
      GoRoute(
        path: '/portal/sessao',
        builder: (_, _) => const PortalSessionEndedPage(),
      ),
    ],
  );
});
