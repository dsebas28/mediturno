import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/core/storage/token_storage.dart';

import '../support/fake_repositories.dart';
import '../support/fakes.dart';
import '../support/test_app.dart';

/// Pestaña de la barra de navegación inferior (evita ambigüedad con textos iguales en pantalla).
Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

AuthTokens _tokens(String role) => AuthTokens(
  accessToken: buildJwt(roles: [role]),
  refreshToken: 'r1',
);

void main() {
  group('Paciente', () {
    testWidgets('el dashboard saluda y muestra especialidades y médicos', (
      tester,
    ) async {
      await launchApp(tester, tokens: _tokens('ROLE_PATIENT'));

      expect(find.text('Sofía'), findsOneWidget);
      expect(find.text('Especialidades populares'), findsOneWidget);
      // Solo especialidades con médicos, ordenadas por oferta
      expect(find.text('Cardiología'), findsWidgets);
      expect(find.text('Dermatología'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Dr(a). Andrés Rojas'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Dr(a). Camila Herrera'), findsOneWidget);
    });

    testWidgets('una especialidad abre el buscador filtrado', (tester) async {
      final app = await launchApp(tester, tokens: _tokens('ROLE_PATIENT'));

      await tester.tap(find.text('Pediatría').first);
      await tester.pumpAndSettle();

      expect(find.text('Buscar médico'), findsOneWidget);
      expect(app.backend.doctors.searches.last.specialtyId, 2);
      expect(find.text('Dr(a). Camila Herrera'), findsOneWidget);
      expect(find.text('Dr(a). Andrés Rojas'), findsNothing);
    });

    testWidgets('el buscador filtra por texto tras la pausa de escritura', (
      tester,
    ) async {
      final app = await launchApp(tester, tokens: _tokens('ROLE_PATIENT'));
      await tester.tap(find.text('Médicos').first);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'roj');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      expect(app.backend.doctors.searches.last.query, 'roj');
      expect(find.text('Dr(a). Andrés Rojas'), findsOneWidget);
      expect(find.text('Dr(a). Camila Herrera'), findsNothing);
    });

    testWidgets('el perfil del médico muestra su horario y permite reservar', (
      tester,
    ) async {
      await launchApp(tester, tokens: _tokens('ROLE_PATIENT'));
      await tester.scrollUntilVisible(
        find.text('Dr(a). Andrés Rojas'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Dr(a). Andrés Rojas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dr(a). Andrés Rojas'));
      await tester.pumpAndSettle();

      expect(find.text('Registro médico RM-DEV-0002'), findsOneWidget);
      expect(find.text('Lunes'), findsOneWidget);
      expect(find.text('Reservar cita'), findsOneWidget);
    });

    testWidgets('edita sus datos personales', (tester) async {
      final app = await launchApp(tester, tokens: _tokens('ROLE_PATIENT'));
      await tester.tap(_tab('Perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'EPS'),
        'EPS Ficticia',
      );
      final save = find.widgetWithText(FilledButton, 'Guardar cambios');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(app.backend.patients.lastUpdate?.eps, 'EPS Ficticia');
      expect(find.text('Mi perfil'), findsOneWidget);
      expect(find.text('EPS Ficticia'), findsOneWidget);
    });

    testWidgets('lista y cierra sesiones activas', (tester) async {
      final app = await launchApp(tester, tokens: _tokens('ROLE_PATIENT'));
      await tester.tap(_tab('Perfil'));
      await tester.pumpAndSettle();
      final tile = find.text('Sesiones activas');
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      await tester.pumpAndSettle();

      expect(find.text('MediTurno · Android'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cerrar'));
      await tester.pumpAndSettle();

      expect(app.backend.sessions.sessions, isEmpty);
      expect(find.text('No hay sesiones activas'), findsOneWidget);
    });
  });

  group('Médico', () {
    testWidgets('el inicio muestra su nombre y su horario', (tester) async {
      await launchApp(tester, tokens: _tokens('ROLE_DOCTOR'));

      expect(find.text('Dr(a). Rojas'), findsOneWidget);
      expect(find.text('Mi horario de atención'), findsOneWidget);
      expect(find.text('Lunes'), findsOneWidget);
    });

    testWidgets('crea una franja nueva desde la pestaña Horarios', (
      tester,
    ) async {
      final backend = FakeBackend();
      await launchApp(tester, tokens: _tokens('ROLE_DOCTOR'), backend: backend);
      await tester.tap(_tab('Horarios'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nueva franja'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
      await tester.pumpAndSettle();

      // Valores por defecto: lunes 08:00–12:00, turnos de 30 min
      expect(backend.doctors.schedules, hasLength(2));
      expect(find.text('Mis horarios'), findsOneWidget);
    });

    testWidgets('elimina una franja tras confirmar', (tester) async {
      final backend = FakeBackend();
      await launchApp(tester, tokens: _tokens('ROLE_DOCTOR'), backend: backend);
      await tester.tap(_tab('Horarios'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Eliminar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      expect(backend.doctors.deletedScheduleId, 1);
      expect(find.text('Aún no tienes franjas de atención'), findsOneWidget);
    });
  });
}
