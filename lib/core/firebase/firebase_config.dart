class FirebaseConfig {
  static const useEmulators = bool.fromEnvironment('USE_FIREBASE_EMULATORS');
  static const emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
}
