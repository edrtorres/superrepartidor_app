import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:superrepartidor_app/features/auth/domain/entities/auth_session.dart';
import 'package:superrepartidor_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:superrepartidor_app/features/auth/domain/use_cases/sign_in.dart';
import 'package:superrepartidor_app/features/auth/presentation/pages/login_page.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<AuthSession?> watchSession() => const Stream<AuthSession?>.empty();

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets('login form validates required credentials', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginPage(signIn: SignIn(_FakeAuthRepository()))),
    );

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pump();

    expect(find.text('Escribe tu correo.'), findsOneWidget);
    expect(find.text('Escribe tu contraseña.'), findsOneWidget);
  });
}
