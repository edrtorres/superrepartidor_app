import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/delivery_app.dart';
import 'core/firebase/firebase_config.dart';
import 'features/auth/data/data_sources/firebase_auth_data_source.dart';
import 'features/auth/data/repositories/firebase_auth_repository.dart';
import 'features/delivery/data/data_sources/firebase_delivery_data_source.dart';
import 'features/delivery/data/repositories/firebase_delivery_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;
  if (FirebaseConfig.useEmulators) {
    final host = FirebaseConfig.emulatorHost.isNotEmpty
        ? FirebaseConfig.emulatorHost
        : defaultTargetPlatform == TargetPlatform.android
        ? '10.0.2.2'
        : '127.0.0.1';
    await auth.useAuthEmulator(host, 9099);
    firestore.useFirestoreEmulator(host, 8080);
  }

  final authRepository = FirebaseAuthRepository(FirebaseAuthDataSource(auth));
  final deliveryRepository = FirebaseDeliveryRepository(
    FirebaseDeliveryDataSource(firestore, auth),
  );
  runApp(
    DeliveryApp(
      authRepository: authRepository,
      deliveryRepository: deliveryRepository,
    ),
  );
}
