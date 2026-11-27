import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/core/storage/token_storage.dart';
import 'package:mediturno/features/notifications/domain/notification_models.dart';
import 'package:mediturno/features/notifications/push/push_service.dart';

import '../support/fake_repositories.dart';
import '../support/fakes.dart';
import '../support/test_app.dart';

AuthTokens _tokens(String role) => AuthTokens(
  accessToken: buildJwt(roles: [role]),
  refreshToken: 'r1',
);

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

AppNotification _notification({
  int id = 1,
  bool read = false,
  int? appointmentId,
}) => AppNotification(
  id: id,
  type: NotificationKind.confirmed,
  title: 'Cita confirmada',
  body: 'Dr(a). Andrés Rojas confirmó tu cita.',
  appointmentId: appointmentId,
  createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
  read: read,
);

void main() {
  testWidgets(
    'el badge muestra las no leídas y al abrir una se marca y lleva a la cita',
    (tester) async {
      final backend = FakeBackend();
      backend.appointments.upcoming.add(
        fakeAppointment(day: backend.appointments.bookableDay),
      );
      backend.notifications.items
        ..add(_notification(id: 1, appointmentId: 500))
        ..add(_notification(id: 2, read: true));
      await launchApp(
        tester,
        tokens: _tokens('ROLE_PATIENT'),
        backend: backend,
      );

      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );

      await tester.tap(_tab('Avisos'));
      await tester.pumpAndSettle();
      expect(find.text('Notificaciones'), findsOneWidget);
      expect(find.text('Hace 5 min'), findsNWidgets(2));

      await tester.tap(find.text('Cita confirmada').first);
      await tester.pumpAndSettle();

      expect(backend.notifications.items.first.read, isTrue);
      expect(find.text('Detalle de la cita'), findsOneWidget);
    },
  );

  testWidgets('marcar todas como leídas', (tester) async {
    final backend = FakeBackend();
    backend.notifications.items.addAll([
      _notification(id: 1),
      _notification(id: 2),
    ]);
    await launchApp(tester, tokens: _tokens('ROLE_PATIENT'), backend: backend);
    await tester.tap(_tab('Avisos'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Marcar todas como leídas'));
    await tester.pumpAndSettle();

    expect(backend.notifications.items.every((n) => n.read), isTrue);
    expect(find.byTooltip('Marcar todas como leídas'), findsNothing);
  });

  testWidgets(
    'las preferencias se guardan y avisan si el push no está disponible',
    (tester) async {
      final backend = FakeBackend();
      await launchApp(
        tester,
        tokens: _tokens('ROLE_PATIENT'),
        backend: backend,
      );
      await tester.tap(_tab('Avisos'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Preferencias'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('no están activas en este servidor'),
        findsOneWidget,
      );
      await tester.tap(find.text('Recordatorios de citas'));
      await tester.pumpAndSettle();

      expect(backend.notifications.settingsValue.appointmentReminders, isFalse);
    },
  );

  testWidgets(
    'con push: registra el dispositivo al entrar y lo da de baja al salir',
    (tester) async {
      final backend = FakeBackend()
        ..push = FakePushService(token: 'fcm-token-1');
      await launchApp(
        tester,
        tokens: _tokens('ROLE_PATIENT'),
        backend: backend,
      );

      expect(backend.notifications.registered, ['fcm-token-1']);

      await tester.tap(_tab('Perfil'));
      await tester.pumpAndSettle();
      final logout = find.widgetWithText(ListTile, 'Cerrar sesión');
      await tester.ensureVisible(logout);
      await tester.pumpAndSettle();
      await tester.tap(logout);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
      await tester.pumpAndSettle();

      expect(backend.notifications.unregistered, ['fcm-token-1']);
      expect(find.text('Bienvenido de nuevo'), findsOneWidget);
    },
  );

  testWidgets(
    'un push con la app abierta se muestra y tocar uno abre la cita',
    (tester) async {
      final backend = FakeBackend()..push = FakePushService(token: 't');
      backend.appointments.upcoming.add(
        fakeAppointment(day: backend.appointments.bookableDay),
      );
      await launchApp(
        tester,
        tokens: _tokens('ROLE_PATIENT'),
        backend: backend,
      );

      backend.push.foreground.add(
        const PushMessage(
          title: 'Cita confirmada',
          body: 'Tu cita fue confirmada.',
        ),
      );
      await tester.pump();
      // Animación de entrada del SnackBar
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.textContaining('Tu cita fue confirmada.'), findsOneWidget);

      backend.push.opened.add(const PushMessage(appointmentId: 500));
      await tester.pumpAndSettle();
      expect(find.text('Detalle de la cita'), findsOneWidget);
    },
  );

  testWidgets('el médico abre sus notificaciones desde la campana', (
    tester,
  ) async {
    final backend = FakeBackend();
    backend.notifications.items.add(
      AppNotification(
        id: 9,
        type: NotificationKind.created,
        title: 'Nueva cita por confirmar',
        body: 'Sofía Martínez reservó una cita.',
        createdAt: DateTime.now(),
      ),
    );
    await launchApp(tester, tokens: _tokens('ROLE_DOCTOR'), backend: backend);

    await tester.tap(find.byTooltip('Notificaciones'));
    await tester.pumpAndSettle();

    expect(find.text('Nueva cita por confirmar'), findsOneWidget);
  });
}
