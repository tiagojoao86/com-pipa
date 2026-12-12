import '../entities/auth_user.dart';

abstract class AuthRepository {
  AuthUser? get currentUser;
  Stream<AuthUser?> get authStateChanges;
  Future<void> signUp({required String email, required String password});
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();

  /// Exclui a conta no servidor (confirmada com a senha) e encerra a sessão
  /// neste aparelho, sem avisar a mudança: quem chama decide o estado.
  Future<void> deleteAccount(String password);
}
