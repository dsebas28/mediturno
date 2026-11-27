import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/components/brand_logo.dart';
import 'session_controller.dart';

/// Splash: logo animado mientras se restaura la sesión guardada.
/// La navegación posterior la decide el router al cambiar el estado de sesión.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// Límite de espera por si la animación no llega a completarse (p. ej. app en segundo plano).
  static const Duration maxWait = Duration(seconds: 5);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  final _animationDone = Completer<void>();

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  /// Primero se deja terminar la animación del logo y luego se restaura la sesión: al cambiar
  /// el estado, el router navega de inmediato, así que restaurar antes cortaría la animación.
  /// Se espera al final real de la animación (no a un temporizador fijo): en un equipo lento
  /// el primer cuadro llega tarde y un temporizador cortaría el nombre y el lema.
  Future<void> _bootstrap() async {
    await _animationDone.future.timeout(SplashScreen.maxWait, onTimeout: () {});
    if (!mounted) return;
    await ref.read(sessionControllerProvider.notifier).restore();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.1,
            colors: [AppColors.white, Color(0xFFE9F3FC)],
          ),
        ),
        child: Stack(
          children: [
            // Formas suaves de fondo con los colores de la marca
            Positioned(
              top: -80,
              right: -60,
              child: _Blob(220, AppColors.brandBlue.withValues(alpha: 0.08)),
            ),
            Positioned(
              bottom: -100,
              left: -70,
              child: _Blob(260, AppColors.teal.withValues(alpha: 0.10)),
            ),
            Center(
              child: AnimatedBrandLogo(
                size: (width * 0.34).clamp(96.0, 150.0),
                tagline: 'Tu salud, a tiempo',
                onCompleted: () {
                  if (!_animationDone.isCompleted) _animationDone.complete();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob(this.size, this.color);

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
