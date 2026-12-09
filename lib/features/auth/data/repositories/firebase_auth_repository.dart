import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_exception.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../data_sources/firebase_auth_data_source.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  @override
  Stream<AuthSession?> watchSession() => _dataSource.watchSession();

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _dataSource.signIn(email: email, password: password);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageFor(error.code));
    }
  }

  @override
  Future<void> signOut() => _dataSource.signOut();

  String _messageFor(String code) {
    return switch (code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Correo o contraseña incorrectos.',
      'invalid-email' => 'El correo no tiene un formato válido.',
      'user-disabled' => 'Esta cuenta está deshabilitada.',
      'too-many-requests' => 'Demasiados intentos. Prueba más tarde.',
      'network-request-failed' => 'No hay conexión. Revisa tu internet.',
      _ => 'No se pudo iniciar sesión. Intenta de nuevo.',
    };
  }
}
