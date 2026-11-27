import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'brand_logo.dart';

/// Cabecera con el degradado de la marca, curva inferior y formas decorativas.
/// Se usa en los inicios de cada rol y en las pantallas de acceso.
class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    this.overline,
    this.title,
    this.subtitle,
    this.trailing,
    this.bottom,
    this.child,
    this.bottomPadding = AppSpacing.xl,
  });

  /// Texto pequeño sobre el título (p. ej. el saludo).
  final String? overline;
  final String? title;
  final String? subtitle;

  /// Acción en la esquina superior derecha (campana, avatar).
  final Widget? trailing;

  /// Contenido bajo los textos (buscador, estadísticas).
  final Widget? bottom;

  /// Contenido libre en lugar de los textos.
  final Widget? child;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: Stack(
          children: [
            Positioned(top: -60, right: -40, child: _circle(180, 0.10)),
            Positioned(bottom: -70, left: -30, child: _circle(160, 0.07)),
            Positioned(top: 40 + top, right: 90, child: _circle(14, 0.25)),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screen,
                top + AppSpacing.lg,
                AppSpacing.screen,
                bottomPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (child != null)
                    child!
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (overline != null)
                                Text(
                                  overline!,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              if (title != null)
                                Text(
                                  title!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    height: 1.2,
                                  ),
                                ),
                              if (subtitle != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  subtitle!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        ?trailing,
                      ],
                    ),
                  if (bottom != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    bottom!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _circle(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: opacity),
      shape: BoxShape.circle,
    ),
  );
}

/// Botón redondo translúcido para usar sobre la cabecera (campana, ajustes…).
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.badge = 0,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final int badge;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Badge(
          isLabelVisible: badge > 0,
          backgroundColor: AppColors.warning,
          label: Text(badge > 99 ? '99+' : '$badge'),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}

/// El emblema dentro de un "ícono de app" blanco redondeado, como el logo oficial.
class BrandAppIcon extends StatelessWidget {
  const BrandAppIcon({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const FittedBox(child: BrandLogo(size: 100, showName: false)),
    );
  }
}
