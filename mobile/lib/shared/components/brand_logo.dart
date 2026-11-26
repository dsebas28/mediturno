import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Marca de MediTurno: isotipo (cruz médica sobre degradado) + nombre opcional.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 72,
    this.showName = true,
    this.light = false,
  });

  final double size;
  final bool showName;

  /// Variante para fondos oscuros (texto blanco).
  final bool light;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.teal],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Icon(Icons.add_rounded, color: Colors.white, size: size * 0.7),
    );

    if (!showName) {
      return mark;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(height: size * 0.25),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Medi',
                style: TextStyle(color: light ? Colors.white : AppColors.text),
              ),
              TextSpan(
                text: 'Turno',
                style: TextStyle(
                  color: light ? Colors.white : AppColors.primary,
                ),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: size * 0.4,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}
