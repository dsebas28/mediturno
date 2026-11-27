import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mediturno/app.dart';
import 'package:mediturno/core/constants/app_constants.dart';
import 'package:mediturno/core/storage/app_preferences.dart';
import 'package:mediturno/core/storage/token_storage.dart';
import 'package:mediturno/features/administration/data/admin_repository.dart';
import 'package:mediturno/features/appointments/data/appointments_repository.dart';
import 'package:mediturno/features/authentication/data/auth_repository_impl.dart';
import 'package:mediturno/features/doctors/data/doctors_repository.dart';
import 'package:mediturno/features/notifications/data/notifications_repository.dart';
import 'package:mediturno/features/notifications/push/push_service.dart';
import 'package:mediturno/features/patients/data/patients_repository.dart';
import 'package:mediturno/features/profile/data/sessions_repository.dart';
import 'package:mediturno/features/specialties/data/specialties_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_repositories.dart';
import 'fakes.dart';

typedef TestApp = ({
  InMemoryTokenStorage storage,
  FakeAuthRepository auth,
  FakeBackend backend,
});

/// Arranca la app completa con almacenamiento y backend falsos, y espera a que pase el splash.
Future<TestApp> launchApp(
  WidgetTester tester, {
  AuthTokens? tokens,
  bool onboardingSeen = true,
  FakeAuthRepository? auth,
  FakeBackend? backend,
}) async {
  SharedPreferences.setMockInitialValues({
    if (onboardingSeen) StorageKeys.onboardingSeen: true,
  });
  await initializeDateFormatting('es_CO');
  final prefs = await SharedPreferences.getInstance();
  final storage = InMemoryTokenStorage(tokens);
  final authRepository = auth ?? FakeAuthRepository();
  final fakes = backend ?? FakeBackend();

  // Pantalla de teléfono típica, para que los formularios largos se comporten como en un dispositivo.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  // "Reducir movimiento" del sistema: las animaciones en bucle (hélice del login, brillo de
  // los esqueletos) quedan quietas, como para un usuario con esa preferencia.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  await tester.pumpWidget(
    ProviderScope(
      // Sin reintentos automáticos: un error en una prueba debe verse de inmediato.
      retry: (retryCount, error) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        tokenStorageProvider.overrideWithValue(storage),
        authRepositoryProvider.overrideWithValue(authRepository),
        specialtiesRepositoryProvider.overrideWithValue(fakes.specialties),
        doctorsRepositoryProvider.overrideWithValue(fakes.doctors),
        patientsRepositoryProvider.overrideWithValue(fakes.patients),
        sessionsRepositoryProvider.overrideWithValue(fakes.sessions),
        appointmentsRepositoryProvider.overrideWithValue(fakes.appointments),
        notificationsRepositoryProvider.overrideWithValue(fakes.notifications),
        pushServiceProvider.overrideWithValue(fakes.push),
        adminRepositoryProvider.overrideWithValue(fakes.admin),
      ],
      child: const MediTurnoApp(),
    ),
  );
  // El splash espera el final de la animación del logo (2 s + 0,25 s de pausa) y luego el
  // router redirige. Se avanza cuadro a cuadro: la animación empieza a contar en su primer
  // cuadro, no al montarse.
  for (var i = 0; i < 26; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle();
  return (storage: storage, auth: authRepository, backend: fakes);
}
