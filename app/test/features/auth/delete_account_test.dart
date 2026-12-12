import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pipa/core/network/api_client.dart';
import 'package:pipa/core/network/network_providers.dart';
import 'package:pipa/features/auth/domain/entities/auth_user.dart';
import 'package:pipa/features/auth/domain/repositories/auth_repository.dart';
import 'package:pipa/features/auth/providers/auth_providers.dart';
import 'package:pipa/features/auth/providers/auth_state.dart';
import 'package:pipa/features/player/presentation/widgets/settings/delete_account_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuth implements AuthRepository {
  AuthUser? user = const AuthUser(id: 'u1', email: 'ana@teste.pipa');
  final deleted = <String>[];

  @override
  AuthUser? get currentUser => user;
  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();
  @override
  Future<void> signUp({required String email, required String password}) =>
      throw UnimplementedError();
  @override
  Future<void> signIn({required String email, required String password}) =>
      throw UnimplementedError();
  @override
  Future<void> signOut() async => user = null;
  @override
  Future<void> deleteAccount(String password) async {
    if (password != 'certa') {
      throw const ApiException(400, 'Senha incorreta.');
    }
    deleted.add(password);
    user = null;
  }
}

void main() {
  late _FakeAuth auth;
  late ProviderContainer container;
  var cleared = 0;
  var detached = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'device_nickname': 'Ana'});
    auth = _FakeAuth();
    cleared = 0;
    detached = 0;
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        apiConfiguredProvider.overrideWithValue(true),
        authRepositoryProvider.overrideWithValue(auth),
        clearLocalDataProvider.overrideWithValue(() async => cleared++),
        detachLocalDataProvider.overrideWithValue(() async => detached++),
      ],
    );
  });

  tearDown(() => container.dispose());

  Future<Future<bool>> open(WidgetTester tester) async {
    late Future<bool> result;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showDeleteAccountDialog(context),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    // 1ª etapa: só a explicação
    expect(find.textContaining('no app e no portal'), findsOneWidget);
    expect(find.textContaining('"Sair da conta"'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();
    // 2ª etapa: aviso e senha
    expect(find.textContaining('Você tem certeza'), findsOneWidget);
    return result;
  }

  testWidgets('cancelar na primeira etapa não exclui', (tester) async {
    late Future<bool> result;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => result = showDeleteAccountDialog(context),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
    expect(auth.deleted, isEmpty);
  });

  testWidgets('senha errada mostra o erro e não exclui', (tester) async {
    await open(tester);
    await tester.tap(find.text('Excluir minha conta'));
    await tester.pump();
    expect(find.text('Digite a sua senha.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'errada');
    await tester.tap(find.text('Excluir minha conta'));
    await tester.pumpAndSettle();
    expect(find.text('Senha incorreta.'), findsOneWidget);
    expect(auth.deleted, isEmpty);
    expect(cleared, 0);
    expect(container.read(authStateProvider), isA<AuthAuthenticated>());
  });

  testWidgets('senha certa exclui, limpa o tablet e fica sem conta', (
    tester,
  ) async {
    final result = await open(tester);
    await tester.enterText(find.byType(TextField), 'certa');
    await tester.tap(find.text('Excluir minha conta'));
    await tester.pumpAndSettle();

    expect(await result, isTrue);
    expect(find.text('Excluir conta?'), findsNothing);
    expect(auth.deleted, ['certa']);
    expect(cleared, 1);
    expect(container.read(authStateProvider), isA<AuthGuest>());
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('device_nickname'), isNull);
    expect(prefs.getBool('guest_mode'), isTrue);
  });

  test('sair mantém as pranchas; sair apagando limpa só o aparelho', () async {
    final notifier = container.read(authStateProvider.notifier);
    await notifier.signOut();
    expect((detached, cleared), (1, 0));

    auth.user = const AuthUser(id: 'u1', email: 'ana@teste.pipa');
    await notifier.signOut(clearDevice: true);
    expect((detached, cleared), (1, 1));
    expect(auth.deleted, isEmpty, reason: 'a conta não é excluída');
    expect(container.read(authStateProvider), isA<AuthGuest>());
  });
}
