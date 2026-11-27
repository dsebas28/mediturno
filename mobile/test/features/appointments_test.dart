import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/core/errors/app_exception.dart';
import 'package:mediturno/core/storage/token_storage.dart';
import 'package:mediturno/core/utils/clinic_time.dart';
import 'package:mediturno/features/appointments/domain/appointment_models.dart';
import 'package:mediturno/features/appointments/presentation/widgets/appointment_widgets.dart';
import 'package:table_calendar/table_calendar.dart';

import '../support/fake_repositories.dart';
import '../support/fakes.dart';
import '../support/test_app.dart';

AuthTokens _tokens(String role) => AuthTokens(
  accessToken: buildJwt(roles: [role]),
  refreshToken: 'r1',
);

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Abre el calendario de reserva del Dr. Rojas desde el dashboard del paciente.
Future<void> _openBooking(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Dr(a). Andrés Rojas'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(find.text('Dr(a). Andrés Rojas'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Dr(a). Andrés Rojas'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Reservar cita'));
  await tester.pumpAndSettle();
}

/// Toca el día con turnos en el calendario (pasando de mes si hace falta).
Future<void> _pickDay(WidgetTester tester, DateTime day) async {
  final today = DateTime.now();
  if (day.month != today.month) {
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
  }
  // La vista mensual repite números de los meses vecinos (días de relleno): los días altos
  // del mes previo aparecen al inicio y los bajos del siguiente al final.
  final cells = find.descendant(
    of: find.byType(TableCalendar<TimeSlot>),
    matching: find.text('${day.day}'),
  );
  await tester.tap(day.day > 15 ? cells.last : cells.first);
  await tester.pumpAndSettle();
}

void main() {
  test('ClinicTime conserva la hora del consultorio sin convertir de zona', () {
    final wall = ClinicTime.wallClock('2030-03-04T08:00:00-05:00');
    expect((wall.hour, wall.minute, wall.day), (8, 0, 4));
    expect(ClinicTime.instant('2030-03-04T08:00:00-05:00').toUtc().hour, 13);
  });

  group('Reserva (paciente)', () {
    testWidgets('elige día y hora en el calendario y confirma la reserva', (
      tester,
    ) async {
      final app = await launchApp(tester, tokens: _tokens('ROLE_PATIENT'));
      await _openBooking(tester);

      expect(find.text('Elige un horario'), findsOneWidget);
      await _pickDay(tester, app.backend.appointments.bookableDay);
      final day = app.backend.appointments.bookableDay;
      final afternoon = find.text(
        AppointmentFormat.time(DateTime(day.year, day.month, day.day, 14)),
      );
      await tester.scrollUntilVisible(
        afternoon,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await _tapVisible(tester, afternoon);
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.textContaining('Continuar'));

      expect(find.text('Confirmar cita'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Control anual');
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Confirmar reserva'),
      );

      final booking = app.backend.appointments.lastBooking!;
      expect(booking.doctorId, 10);
      expect(booking.specialtyId, 4);
      expect(booking.startAt, endsWith('T14:00:00-05:00'));
      expect(booking.reason, 'Control anual');
      expect(find.text('¡Cita reservada!'), findsOneWidget);

      await tester.tap(find.text('Ver mi cita'));
      await tester.pumpAndSettle();
      expect(find.text('Detalle de la cita'), findsOneWidget);
      expect(find.text('Pendiente'), findsOneWidget);
    });

    testWidgets(
      'si el turno se ocupó mientras confirmaba, lo informa y permite elegir otro',
      (tester) async {
        final app = await launchApp(tester, tokens: _tokens('ROLE_PATIENT'));
        app.backend.appointments.nextError = const ApiException(
          statusCode: 409,
          code: 'SLOT_UNAVAILABLE',
          message: 'El horario seleccionado ya no está disponible.',
        );
        await _openBooking(tester);
        await _pickDay(tester, app.backend.appointments.bookableDay);
        await tester.tap(find.textContaining('8:00'));
        await tester.pumpAndSettle();
        await _tapVisible(tester, find.textContaining('Continuar'));
        await _tapVisible(
          tester,
          find.widgetWithText(FilledButton, 'Confirmar reserva'),
        );

        expect(
          find.text('El horario seleccionado ya no está disponible.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Elegir otro horario'));
        await tester.pumpAndSettle();
        expect(find.text('Reservar cita'), findsOneWidget);
      },
    );
  });

  group('Mis citas (paciente)', () {
    testWidgets('la próxima cita aparece en el dashboard y en Mis citas', (
      tester,
    ) async {
      final backend = FakeBackend();
      backend.appointments.upcoming.add(
        fakeAppointment(day: backend.appointments.bookableDay),
      );
      await launchApp(
        tester,
        tokens: _tokens('ROLE_PATIENT'),
        backend: backend,
      );

      expect(
        find.textContaining('Dr(a). Andrés Rojas · Cardiología · Pendiente'),
        findsOneWidget,
      );

      await tester.tap(_tab('Citas'));
      await tester.pumpAndSettle();
      expect(find.text('Mis citas'), findsOneWidget);
      expect(find.text('Dr(a). Andrés Rojas'), findsOneWidget);

      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();
      expect(find.text('Aún no tienes historial'), findsOneWidget);
    });

    testWidgets('cancela una cita desde su detalle', (tester) async {
      final backend = FakeBackend();
      backend.appointments.upcoming.add(
        fakeAppointment(day: backend.appointments.bookableDay),
      );
      await launchApp(
        tester,
        tokens: _tokens('ROLE_PATIENT'),
        backend: backend,
      );
      await tester.tap(_tab('Citas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dr(a). Andrés Rojas'));
      await tester.pumpAndSettle();

      await _tapVisible(
        tester,
        find.widgetWithText(OutlinedButton, 'Cancelar cita'),
      );
      await tester.enterText(find.byType(TextField), 'Viaje');
      await tester.tap(find.widgetWithText(FilledButton, 'Cancelar cita'));
      await tester.pumpAndSettle();

      expect(backend.appointments.calls, contains('cancel:500'));
      expect(find.text('Cancelada'), findsOneWidget);
      expect(find.text('Cancelada por el paciente'), findsOneWidget);
    });
  });

  group('Agenda (médico)', () {
    testWidgets('ve la cita del día en su agenda y la confirma', (
      tester,
    ) async {
      final backend = FakeBackend();
      final today = DateTime.now();
      final day = DateTime(today.year, today.month, today.day);
      backend.appointments.upcoming.add(
        fakeAppointment(
          id: 700,
          day: day,
          hour: 23,
          actions: const AppointmentActions(canConfirm: true, canCancel: true),
        ),
      );
      await launchApp(tester, tokens: _tokens('ROLE_DOCTOR'), backend: backend);
      await tester.tap(_tab('Agenda'));
      await tester.pumpAndSettle();

      expect(find.text('Mi agenda'), findsOneWidget);
      expect(find.text('Sofía Martínez'), findsOneWidget);
      await tester.tap(find.text('Sofía Martínez'));
      await tester.pumpAndSettle();

      expect(find.text('Paciente'), findsOneWidget);
      expect(find.text('CC 1000000001'), findsOneWidget);
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Confirmar cita'),
      );

      expect(backend.appointments.calls, contains('confirm:700'));
      expect(find.text('Confirmada'), findsOneWidget);
    });

    testWidgets('lista sus pacientes', (tester) async {
      await launchApp(tester, tokens: _tokens('ROLE_DOCTOR'));
      await tester.tap(_tab('Pacientes'));
      await tester.pumpAndSettle();

      expect(find.text('Mis pacientes'), findsOneWidget);
      expect(find.text('Sofía Martínez'), findsOneWidget);
    });
  });
}
