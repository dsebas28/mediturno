import 'package:material_ui/material_ui.dart';

/// Paleta de MediTurno.
abstract final class AppColors {
  static const Color primary = Color(0xFF1769AA);
  static const Color primaryDark = Color(0xFF0F4C7D);
  static const Color primarySoft = Color(0xFFE3EEF8);
  static const Color teal = Color(0xFF20B8A8);
  static const Color tealSoft = Color(0xFFDDF5F2);
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF5F7FA);
  static const Color text = Color(0xFF172B4D);
  static const Color textMuted = Color(0xFF5E6C84);
  static const Color border = Color(0xFFDFE3EA);

  // Estados semánticos (citas, alertas)
  static const Color success = Color(0xFF1F9D55);
  static const Color warning = Color(0xFFE8A317);
  static const Color error = Color(0xFFD64545);
  static const Color info = primary;
}
