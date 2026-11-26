import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/app.dart';
import 'package:mediturno/core/constants/app_constants.dart';
import 'package:mediturno/core/storage/app_preferences.dart';
import 'package:mediturno/core/storage/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

/// Flujo de arranque completo: splash → (onboarding | login | área del rol).
void main() {
  Future<void> launch(
    WidgetTester tester, {
    AuthTokens? tokens,
    bool onboardingSeen = false,
  }) async {
    SharedPreferences.setMockInitialValues({
      if (onboardingSeen) StorageKeys.onboardingSeen: true,
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tokenStorageProvider.overrideWithValue(InMemoryTokenStorage(tokens)),
        ],
        child: const MediTurnoApp(),
      ),
    );
    // Splash visible al menos 900 ms; luego el router redirige.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('primera vez: muestra el onboarding y luego el login', (
    tester,
  ) async {
    await launch(tester);

    expect(find.text('Encuentra a tu especialista'), findsOneWidget);

    await tester.tap(find.text('Omitir'));
    await tester.pumpAndSettle();

    expect(find.text('Inicio de sesión'), findsOneWidget);
  });

  testWidgets('el onboarding avanza página a página', (tester) async {
    await launch(tester);

    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('Reserva en segundos'), findsOneWidget);

    await tester.tap(find.text('Siguiente'));
    await tester.pumpAndSettle();
    expect(find.text('Comenzar'), findsOneWidget);
  });

  testWidgets('con onboarding visto y sin sesión va directo al login', (
    tester,
  ) async {
    await launch(tester, onboardingSeen: true);

    expect(find.text('Inicio de sesión'), findsOneWidget);
  });

  testWidgets('un médico con sesión entra a su área con su navegación', (
    tester,
  ) async {
    await launch(
      tester,
      onboardingSeen: true,
      tokens: AuthTokens(
        accessToken: buildJwt(roles: ['ROLE_DOCTOR']),
        refreshToken: 'r1',
      ),
    );

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Agenda'), findsOneWidget);
    expect(find.text('Pacientes'), findsOneWidget);

    await tester.tap(find.text('Agenda'));
    await tester.pumpAndSettle();
    expect(find.text('Agenda: en construcción'), findsOneWidget);
  });

  testWidgets('cerrar sesión vuelve al login', (tester) async {
    await launch(
      tester,
      onboardingSeen: true,
      tokens: AuthTokens(accessToken: buildJwt(), refreshToken: 'r1'),
    );

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Inicio de sesión'), findsOneWidget);
  });
}
