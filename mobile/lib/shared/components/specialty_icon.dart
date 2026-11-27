import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Traduce la clave de ícono del backend al set de íconos de Material.
/// Una clave desconocida usa un ícono genérico (el catálogo puede crecer sin romper la app).
abstract final class SpecialtyIcons {
  static const Map<String, IconData> _icons = {
    'stethoscope': Icons.medical_services_rounded,
    'child': Icons.child_care_rounded,
    'female': Icons.pregnant_woman_rounded,
    'heart': Icons.favorite_rounded,
    'skin': Icons.face_retouching_natural_rounded,
    'eye': Icons.visibility_rounded,
    'bone': Icons.accessibility_new_rounded,
    'brain': Icons.psychology_alt_rounded,
    'psychology': Icons.self_improvement_rounded,
    'tooth': Icons.sentiment_satisfied_alt_rounded,
  };

  static const List<Color> _palette = [
    AppColors.primary,
    AppColors.teal,
    Color(0xFF7B61FF),
    Color(0xFFE5675C),
    Color(0xFFE8A317),
    Color(0xFF2E9BD6),
  ];

  static IconData of(String? key) =>
      _icons[key] ?? Icons.local_hospital_rounded;

  /// Color estable por especialidad (mismo id → mismo color).
  static Color colorFor(int id) => _palette[id % _palette.length];
}

/// Ícono de especialidad dentro de un círculo de color suave.
class SpecialtyBadge extends StatelessWidget {
  const SpecialtyBadge({
    super.key,
    required this.id,
    required this.icon,
    this.size = 48,
  });

  final int id;
  final String? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = SpecialtyIcons.colorFor(id);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(SpecialtyIcons.of(icon), color: color, size: size * 0.52),
    );
  }
}
