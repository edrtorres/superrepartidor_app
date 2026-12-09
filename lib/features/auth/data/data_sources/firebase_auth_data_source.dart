import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_session.dart';

class FirebaseAuthDataSource {
  FirebaseAuthDataSource(this._auth);

  final FirebaseAuth _auth;

  Stream<AuthSession?> watchSession() {
    return _auth.authStateChanges().map((user) {
      if (user == null) return null;
      return AuthSession(uid: user.uid, email: user.email);
    });
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() => _auth.signOut();
}
