import 'package:flutter/material.dart';

import '../features/auth/domain/entities/auth_session.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/use_cases/sign_in.dart';
import '../features/auth/domain/use_cases/sign_out.dart';
import '../features/delivery/domain/repositories/delivery_repository.dart';
import '../features/delivery/domain/use_cases/get_delivery_address.dart';
import '../features/delivery/domain/use_cases/mark_order_delivered.dart';
import '../features/delivery/domain/use_cases/watch_assigned_orders.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/delivery/presentation/pages/orders_page.dart';

class DeliveryApp extends StatelessWidget {
  const DeliveryApp({
    required this.authRepository,
    required this.deliveryRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final DeliveryRepository deliveryRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Super Repartidor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B58),
          surface: const Color(0xFFF7F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        useMaterial3: true,
      ),
      home: _SessionGate(
        authRepository: authRepository,
        deliveryRepository: deliveryRepository,
      ),
    );
  }
}

class _SessionGate extends StatelessWidget {
  const _SessionGate({
    required this.authRepository,
    required this.deliveryRepository,
  });

  final AuthRepository authRepository;
  final DeliveryRepository deliveryRepository;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthSession?>(
      stream: authRepository.watchSession(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _SessionErrorPage(
            message: 'No se pudo comprobar la sesión. Intenta de nuevo.',
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingPage();
        }
        final session = snapshot.data;
        if (session == null) {
          return LoginPage(signIn: SignIn(authRepository));
        }
        return OrdersPage(
          session: session,
          watchAssignedOrders: WatchAssignedOrders(deliveryRepository),
          getDeliveryAddress: GetDeliveryAddress(deliveryRepository),
          markOrderDelivered: MarkOrderDelivered(deliveryRepository),
          signOut: SignOut(authRepository),
        );
      },
    );
  }
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _SessionErrorPage extends StatelessWidget {
  const _SessionErrorPage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(message)));
  }
}
