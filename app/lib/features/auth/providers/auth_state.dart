import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.loading() = AuthLoading;
  const factory AuthState.unauthenticated() = AuthUnauthenticated;

  /// Usando o app sem conta: tudo funciona, só não sincroniza.
  const factory AuthState.guest() = AuthGuest;
  const factory AuthState.needsNickname(String email) = AuthNeedsNickname;
  const factory AuthState.authenticated({
    required String email,
    required String nickname,
  }) = AuthAuthenticated;
}
