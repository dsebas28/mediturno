/// Validaciones de formularios. Replican las reglas del backend para dar retroalimentación
/// inmediata; el servidor vuelve a validar siempre.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _password = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,72}$',
  );
  static final RegExp _document = RegExp(r'^[A-Za-z0-9]{4,20}$');
  static final RegExp _phone = RegExp(r'^\+?[0-9]{7,15}$');
  static final RegExp _resetCode = RegExp(r'^[0-9A-Za-z]{5}-?[0-9A-Za-z]{5}$');

  static const String passwordRule =
      'Entre 8 y 72 caracteres, con mayúscula, minúscula y número';

  /// [message] completo (p. ej. 'La contraseña es obligatoria') para respetar el género gramatical.
  static String? required(String? value, String message) =>
      (value == null || value.trim().isEmpty) ? message : null;

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'El correo es obligatorio';
    if (v.length > 254 || !_email.hasMatch(v)) return 'El correo no es válido';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'La contraseña es obligatoria';
    if (!_password.hasMatch(v)) return passwordRule;
    return null;
  }

  static String? Function(String?) confirmPassword(
    String Function() original,
  ) =>
      (value) => value != original() ? 'Las contraseñas no coinciden' : null;

  static String? name(String? value, String field) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field es obligatorio';
    if (v.length > 80) return '$field admite máximo 80 caracteres';
    return null;
  }

  static String? document(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'El número de documento es obligatorio';
    return _document.hasMatch(v)
        ? null
        : 'Entre 4 y 20 letras o números, sin espacios';
  }

  /// Opcional: solo valida si se escribió algo.
  static String? optionalPhone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    return _phone.hasMatch(v) ? null : 'Entre 7 y 15 dígitos';
  }

  static String? resetCode(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'El código es obligatorio';
    return _resetCode.hasMatch(v)
        ? null
        : 'El código tiene el formato XXXXX-XXXXX';
  }
}
