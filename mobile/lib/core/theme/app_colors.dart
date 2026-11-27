import 'package:material_ui/material_ui.dart';

/// Paleta de MediTurno, tomada del logo de la marca.
abstract final class AppColors {
  /// Azul principal (botones, enlaces). Variante más oscura del azul del calendario para
  /// cumplir contraste AA con texto blanco.
  static const Color primary = Color(0xFF0A6DC2);

  /// Azul del calendario del logo.
  static const Color brandBlue = Color(0xFF0C83D7);

  /// Azul marino del texto "Medi" y del estetoscopio.
  static const Color navy = Color(0xFF02306C);
  static const Color primaryDark = navy;
  static const Color primarySoft = Color(0xFFE6F1FB);

  /// Turquesa de la cruz y del texto "Turno".
  static const Color teal = Color(0xFF02A9B7);
  static const Color tealBright = Color(0xFF14C8C0);
  static const Color tealSoft = Color(0xFFDDF5F5);

  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF4F8FD);
  static const Color text = Color(0xFF0F2547);
  static const Color textMuted = Color(0xFF5E6C84);
  static const Color border = Color(0xFFE1E8F0);

  // Estados semánticos
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFE29A12);
  static const Color error = Color(0xFFD64545);
  static const Color info = primary;

  /// Degradado de marca (calendario → cruz), usado en cabeceras y botones destacados.
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A5FB4), brandBlue, teal],
    stops: [0, 0.55, 1],
  );

  // ------------------------------------------------------------ acceso (tema oscuro)

  /// Fondo de las pantallas de acceso: azul petróleo casi negro.
  static const Color authBackground = Color(0xFF03141A);
  static const Color authBackgroundTop = Color(0xFF052129);
  static const Color authCard = Color(0xFF0A1E25);
  static const Color authField = Color(0xFF051419);
  static const Color authBorder = Color(0xFF173840);
  static const Color authLabel = Color(0xFFA7EBD0);
  static const Color authMuted = Color(0xFF7D9DA3);
  static const Color authError = Color(0xFFFF8A80);

  /// Acentos luminosos de la hélice y del botón principal.
  static const Color lime = Color(0xFFA3E635);
  static const Color cyan = Color(0xFF22D3EE);

  /// Degradado "vital": lima → turquesa de la marca → cian.
  static const LinearGradient vitalGradient = LinearGradient(
    colors: [lime, tealBright, cyan],
    stops: [0, 0.55, 1],
  );

  /// Sombra suave y amplia para tarjetas flotantes.
  static List<BoxShadow> softShadow([double opacity = 0.08]) => [
    BoxShadow(
      color: navy.withValues(alpha: opacity),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}
