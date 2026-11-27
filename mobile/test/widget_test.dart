import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/core/storage/token_storage.dart';

import 'support/fakes.dart';
import 'support/test_app.dart';

/// Flujo de arranque completo: splash → (onboarding | login | área del rol).
void main() {
  testWidgets('primera vez: muestra el onboarding y luego el login', (
    tester,
  ) async {
    await launchApp(tester, onboardingSeen: false);

    expect(find.text('Encuentra a tu especialista'), findsOneWidget);

    await tester.tap(find.text('Omitir'));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido de nuevo'), findsOneWidget);
  });

  testWidgets('el onboarding avanza página a página', (tester) async {
    await launchApp(tester, onboardingSeen: false);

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
    await launchApp(tester);

    expect(find.text('Bienvenido de nuevo'), findsOneWidget);
  });

  testWidgets('un médico con sesión entra a su área con su navegación', (
    tester,
  ) async {
    await launchApp(
      tester,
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
    expect(find.text('Mi agenda'), findsOneWidget);
  });

  testWidgets('cerrar sesión revoca en el servidor y vuelve al login', (
    tester,
  ) async {
    final app = await launchApp(
      tester,
      tokens: AuthTokens(accessToken: buildJwt(), refreshToken: 'r-actual'),
    );

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    final logoutTile = find.widgetWithText(ListTile, 'Cerrar sesión');
    await tester.ensureVisible(logoutTile);
    await tester.pumpAndSettle();
    await tester.tap(logoutTile);
    await tester.pumpAndSettle();
    // Diálogo de confirmación
    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido de nuevo'), findsOneWidget);
    expect(app.auth.loggedOutToken, 'r-actual');
    expect(app.storage.tokens, isNull);
  });
}
