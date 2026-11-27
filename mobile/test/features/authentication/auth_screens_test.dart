import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mediturno/core/errors/app_exception.dart';
import 'package:mediturno/features/authentication/domain/document_type.dart';

import '../../support/fakes.dart';
import '../../support/test_app.dart';

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _tapButton(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  group('Login', () {
    testWidgets('valida los campos antes de llamar al servidor', (
      tester,
    ) async {
      final app = await launchApp(tester);

      await _tapButton(tester, 'Iniciar sesión');

      expect(find.text('El correo es obligatorio'), findsOneWidget);
      expect(find.text('La contraseña es obligatoria'), findsOneWidget);
      expect(app.auth.calls, isEmpty);
    });

    testWidgets('muestra el error del servidor', (tester) async {
      final auth = FakeAuthRepository()
        ..nextError = const ApiException(
          statusCode: 401,
          code: 'INVALID_CREDENTIALS',
          message: 'Correo o contraseña incorrectos.',
        );
      await launchApp(tester, auth: auth);

      await tester.enterText(_field('Correo electrónico'), 'ana@test.dev');
      await tester.enterText(_field('Contraseña'), 'Incorrecta1');
      await _tapButton(tester, 'Iniciar sesión');

      expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
      expect(find.text('Bienvenido de nuevo'), findsOneWidget);
    });

    testWidgets('con credenciales válidas entra al área del rol', (
      tester,
    ) async {
      final auth = FakeAuthRepository()..roles = ['ROLE_DOCTOR'];
      final app = await launchApp(tester, auth: auth);

      await tester.enterText(_field('Correo electrónico'), 'laura@test.dev');
      await tester.enterText(_field('Contraseña'), 'Segura2026');
      await _tapButton(tester, 'Iniciar sesión');

      expect(app.auth.calls, ['login:laura@test.dev']);
      expect(app.storage.tokens, isNotNull);
      expect(find.text('Agenda'), findsOneWidget);
    });
  });

  group('Registro', () {
    Future<void> openRegister(WidgetTester tester) async {
      await tester.tap(find.text('Regístrate'));
      await tester.pumpAndSettle();
    }

    Future<void> fillValidForm(WidgetTester tester) async {
      await tester.enterText(_field('Nombres'), 'Sofía');
      await tester.enterText(_field('Apellidos'), 'Martínez');
      await tester.enterText(_field('Número de documento'), '1000000001');
      await tester.enterText(_field('Correo electrónico'), 'sofia@test.dev');
      await tester.enterText(_field('Contraseña'), 'Segura2026');
      await tester.enterText(_field('Confirmar contraseña'), 'Segura2026');
    }

    testWidgets('exige aceptar la política de datos', (tester) async {
      final app = await launchApp(tester);
      await openRegister(tester);
      await fillValidForm(tester);

      await _tapButton(tester, 'Crear cuenta');

      expect(
        find.text(
          'Debes aceptar la política de tratamiento de datos para continuar',
        ),
        findsOneWidget,
      );
      expect(app.auth.calls, isEmpty);
    });

    testWidgets('valida política de contraseña y confirmación', (tester) async {
      await launchApp(tester);
      await openRegister(tester);
      await fillValidForm(tester);
      await tester.enterText(_field('Contraseña'), 'debil');
      await tester.enterText(_field('Confirmar contraseña'), 'otra');

      await _tapButton(tester, 'Crear cuenta');

      expect(
        find.text('Entre 8 y 72 caracteres, con mayúscula, minúscula y número'),
        findsWidgets,
      );
      expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
    });

    testWidgets('registra al paciente y entra a su área', (tester) async {
      final app = await launchApp(tester);
      await openRegister(tester);
      await fillValidForm(tester);
      final checkbox = find.byType(Checkbox);
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);

      await _tapButton(tester, 'Crear cuenta');

      final request = app.auth.lastRegister!;
      expect(request.email, 'sofia@test.dev');
      expect(request.documentType, DocumentType.cc);
      expect(request.acceptPrivacyPolicy, isTrue);
      expect(request.phone, isNull);
      expect(find.text('Citas'), findsOneWidget); // navegación del paciente
    });

    testWidgets('muestra errores de campo devueltos por el servidor', (
      tester,
    ) async {
      final auth = FakeAuthRepository()
        ..nextError = const ApiException(
          statusCode: 409,
          code: 'DUPLICATE_RESOURCE',
          message: 'Ya existe una cuenta registrada con ese correo.',
        );
      await launchApp(tester, auth: auth);
      await openRegister(tester);
      await fillValidForm(tester);
      final checkbox = find.byType(Checkbox);
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);

      await _tapButton(tester, 'Crear cuenta');

      expect(
        find.text('Ya existe una cuenta registrada con ese correo.'),
        findsOneWidget,
      );
    });
  });

  group('Recuperación de contraseña', () {
    testWidgets('pide el código y luego restablece la contraseña', (
      tester,
    ) async {
      final app = await launchApp(tester);
      await tester.tap(find.text('¿Olvidaste tu contraseña?'));
      await tester.pumpAndSettle();

      await tester.enterText(_field('Correo electrónico'), 'ana@test.dev');
      await _tapButton(tester, 'Enviar código');
      expect(find.text('Revisa tu correo'), findsOneWidget);

      await tester.enterText(_field('Código de verificación'), '7KQ2M-9XH4P');
      await tester.enterText(_field('Nueva contraseña'), 'NuevaClave2026');
      await tester.enterText(_field('Confirmar contraseña'), 'NuevaClave2026');
      await _tapButton(tester, 'Restablecer contraseña');

      expect(app.auth.calls, ['forgot:ana@test.dev', 'reset']);
      expect(app.auth.lastResetCode, '7KQ2M-9XH4P');
      expect(find.text('Bienvenido de nuevo'), findsOneWidget);
      expect(
        find.text('Contraseña actualizada. Ya puedes iniciar sesión.'),
        findsOneWidget,
      );
    });

    testWidgets('un código inválido muestra el mensaje del servidor', (
      tester,
    ) async {
      final auth = FakeAuthRepository();
      await launchApp(tester, auth: auth);
      await tester.tap(find.text('¿Olvidaste tu contraseña?'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('Correo electrónico'), 'ana@test.dev');
      await _tapButton(tester, 'Enviar código');

      auth.nextError = const ApiException(
        statusCode: 400,
        code: 'INVALID_RESET_CODE',
        message: 'El código no es válido o ya expiró. Solicita uno nuevo.',
      );
      await tester.enterText(_field('Código de verificación'), 'AAAAA-BBBBB');
      await tester.enterText(_field('Nueva contraseña'), 'NuevaClave2026');
      await tester.enterText(_field('Confirmar contraseña'), 'NuevaClave2026');
      await _tapButton(tester, 'Restablecer contraseña');

      expect(
        find.text('El código no es válido o ya expiró. Solicita uno nuevo.'),
        findsOneWidget,
      );
    });
  });
}
