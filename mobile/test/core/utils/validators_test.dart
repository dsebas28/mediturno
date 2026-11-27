import 'package:flutter_test/flutter_test.dart';
import 'package:mediturno/core/utils/validators.dart';

void main() {
  test('email', () {
    expect(Validators.email(''), 'El correo es obligatorio');
    expect(Validators.email('no-es-correo'), 'El correo no es válido');
    expect(Validators.email(' ana@test.dev '), isNull);
  });

  test('contraseña: misma política que el backend', () {
    expect(Validators.password('Segura2026'), isNull);
    expect(
      Validators.password('segura2026'),
      Validators.passwordRule,
    ); // sin mayúscula
    expect(
      Validators.password('SEGURA2026'),
      Validators.passwordRule,
    ); // sin minúscula
    expect(
      Validators.password('SeguraClave'),
      Validators.passwordRule,
    ); // sin número
    expect(Validators.password('Ab1'), Validators.passwordRule); // corta
    expect(
      Validators.password('Aa1${'x' * 70}'),
      Validators.passwordRule,
    ); // > 72
  });

  test('confirmación de contraseña', () {
    final validator = Validators.confirmPassword(() => 'Segura2026');
    expect(validator('Segura2026'), isNull);
    expect(validator('Otra2026'), 'Las contraseñas no coinciden');
  });

  test('documento y teléfono', () {
    expect(Validators.document('1000000001'), isNull);
    expect(Validators.document('12 34'), isNotNull);
    expect(Validators.optionalPhone(''), isNull);
    expect(Validators.optionalPhone('+573001234567'), isNull);
    expect(Validators.optionalPhone('12'), isNotNull);
  });

  test('código de recuperación con o sin guion', () {
    expect(Validators.resetCode('7KQ2M-9XH4P'), isNull);
    expect(Validators.resetCode('7kq2m9xh4p'), isNull);
    expect(Validators.resetCode('123'), isNotNull);
  });
}
