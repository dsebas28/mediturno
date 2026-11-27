import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/core/storage/token_storage.dart';
import 'package:mediturno/features/appointments/domain/appointment_models.dart';
import 'package:mediturno/features/appointments/presentation/widgets/appointment_widgets.dart';

import 'package:mediturno/shared/widgets/primary_button.dart';

import '../support/fake_repositories.dart';
import '../support/fakes.dart';
import '../support/test_app.dart';

AuthTokens _adminTokens() => AuthTokens(
  accessToken: buildJwt(email: 'admin@test.dev', roles: ['ROLE_ADMIN']),
  refreshToken: 'r1',
);

/// Desplaza la lista principal visible hasta construir y mostrar [finder].
Future<void> _scrollTo(WidgetTester tester, Finder finder, {double dx = 0}) =>
    tester.dragUntilVisible(
      finder,
      find.byType(Scrollable).first,
      Offset(dx, dx == 0 ? -200 : 0),
    );

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('el panel muestra indicadores, la gráfica mensual y el ranking', (
    tester,
  ) async {
    await launchApp(tester, tokens: _adminTokens());

    expect(find.text('Panel administrativo'), findsOneWidget);
    expect(find.text('17'), findsOneWidget); // citas hoy
    expect(find.byType(BarChart), findsOneWidget);

    await _scrollTo(tester, find.text('1. Medicina General'));
    expect(find.text('Atendida'), findsOneWidget);
    expect(find.text('240'), findsOneWidget);
  });

  testWidgets('en tablet o computador la navegación es un menú lateral', (
    tester,
  ) async {
    await launchApp(tester, tokens: _adminTokens());
    // 1366 × 800 lógicos, como un portátil.
    tester.view.physicalSize = const Size(1366 * 2.75, 800 * 2.75);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Usuarios'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sofía Martínez'), findsOneWidget);
  });

  testWidgets('crea un médico validando especialidades y vuelve al listado', (
    tester,
  ) async {
    final app = await launchApp(tester, tokens: _adminTokens());

    await tester.tap(find.text('Médicos').first);
    await tester.pumpAndSettle();
    expect(find.text('Dr(a). Andrés Rojas'), findsOneWidget);

    await tester.tap(find.text('Nuevo médico'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Correo'),
      'laura@test.dev',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contraseña temporal'),
      'Segura2026',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nombres'),
      'Laura',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Apellidos'),
      'Ficticia',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Registro médico'),
      'RM-2002',
    );

    final submit = find.text('Crear médico');
    await _scrollTo(tester, submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Selecciona al menos una especialidad'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Pediatría'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Dr(a). Laura Ficticia'), findsOneWidget);
    expect(app.backend.admin.calls.last['specialtyIds'], [5]);
    expect(app.backend.admin.calls.last['email'], 'laura@test.dev');
  });

  testWidgets('desbloquea una cuenta desde la pestaña Usuarios', (
    tester,
  ) async {
    final app = await launchApp(tester, tokens: _adminTokens());

    await tester.tap(_tab('Usuarios'));
    await tester.pumpAndSettle();
    expect(find.text('Bloqueado'), findsOneWidget);

    await tester.tap(find.text('Sofía Martínez'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desbloquear'));
    await tester.pumpAndSettle();

    expect(find.text('Cuenta desbloqueada.'), findsOneWidget);
    expect(find.text('Bloqueado'), findsNothing);
    expect(app.backend.admin.userList[1].temporarilyLocked, isFalse);
  });

  testWidgets('el administrador no ve la opción de desactivarse a sí mismo', (
    tester,
  ) async {
    await launchApp(tester, tokens: _adminTokens());
    await tester.tap(_tab('Usuarios'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('admin@test.dev'));
    await tester.pumpAndSettle();
    expect(find.text('Desactivar cuenta'), findsNothing);
  });

  testWidgets(
    'filtra citas por estado y abre el detalle sin la historia clínica',
    (tester) async {
      final backend = FakeBackend();
      final day = DateTime.now().add(const Duration(days: 3));
      backend.admin.appointmentList
        ..add(fakeAppointment(id: 1, day: day, hour: 9))
        ..add(
          fakeAppointment(
            id: 2,
            day: day,
            hour: 10,
            status: AppointmentStatus.cancelled,
            actions: const AppointmentActions(),
          ),
        );
      backend.appointments.upcoming.add(
        fakeAppointment(id: 1, day: day, hour: 9),
      );
      await launchApp(tester, tokens: _adminTokens(), backend: backend);

      await tester.tap(_tab('Citas'));
      await tester.pumpAndSettle();
      expect(find.byType(StatusChip), findsNWidgets(2));

      await tester.dragUntilVisible(
        find.widgetWithText(ChoiceChip, 'Cancelada'),
        find.byType(ListView).first,
        const Offset(-150, 0),
      );
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Cancelada'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Cancelada'));
      await tester.pumpAndSettle();
      expect(find.byType(StatusChip), findsOneWidget);

      await tester.dragUntilVisible(
        find.widgetWithText(ChoiceChip, 'Todas'),
        find.byType(ListView).first,
        const Offset(150, 0),
      );
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Todas'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Todas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sofía Martínez').first);
      await tester.pumpAndSettle();
      expect(find.text('Detalle de la cita'), findsOneWidget);
      expect(find.text('Paciente'), findsOneWidget);
      expect(find.text('Cancelar cita'), findsOneWidget);
    },
  );

  testWidgets('envía un aviso tras confirmar', (tester) async {
    final app = await launchApp(tester, tokens: _adminTokens());

    await tester.tap(find.byTooltip('Enviar aviso'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Médicos'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Título'),
      'Jornada',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mensaje'),
      'El sábado habrá jornada de actualización.',
    );
    await _scrollTo(tester, find.widgetWithText(PrimaryButton, 'Enviar aviso'));
    await tester.tap(find.widgetWithText(PrimaryButton, 'Enviar aviso'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar'));
    await tester.pumpAndSettle();

    expect(find.text('Aviso enviado a 42 personas.'), findsOneWidget);
    expect(app.backend.admin.calls.last['broadcast'], 'DOCTORS');
  });
}
