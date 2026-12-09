import '../entities/auth_session.dart';

abstract interface class AuthRepository {
  Stream<AuthSession?> watchSession();

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();
}
