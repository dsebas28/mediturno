import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Hélice de ADN animada que gira en 3D. Se dibuja por código (sin imágenes ni videos):
/// pesa nada en el paquete y escala sin pixelarse en cualquier pantalla.
///
/// Rendimiento: el `RepaintBoundary` aísla su capa (el resto de la pantalla no se repinta en
/// cada cuadro) y el `AnimationController` se detiene solo cuando la pantalla no está visible.
/// Con "reducir movimiento" activado en el sistema se muestra quieta.
class DnaHelix extends StatefulWidget {
  const DnaHelix({
    super.key,
    this.rungs = 16,
    this.tilt = -0.42,
    this.period = const Duration(seconds: 7),
  });

  /// Número de "peldaños" (pares de bases).
  final int rungs;

  /// Inclinación en radianes (diagonal, como en un microscopio).
  final double tilt;

  /// Tiempo de una vuelta completa.
  final Duration period;

  @override
  State<DnaHelix> createState() => _DnaHelixState();
}

class _DnaHelixState extends State<DnaHelix>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _HelixPainter(
          animation: _c,
          rungs: widget.rungs,
          tilt: widget.tilt,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _HelixPainter extends CustomPainter {
  _HelixPainter({
    required this.animation,
    required this.rungs,
    required this.tilt,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final int rungs;
  final double tilt;

  // Pinceles reutilizados entre cuadros (evita crear objetos en cada repintado).
  final Paint _rung = Paint()
    ..strokeWidth = 1.4
    ..strokeCap = StrokeCap.round;
  final Paint _dot = Paint();
  final Paint _glow = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

  /// Color a lo largo de la hélice: lima arriba, cian en el centro, lima/turquesa abajo.
  static Color _colorAt(double t) {
    if (t < 0.5) {
      return Color.lerp(AppColors.lime, AppColors.cyan, t * 2)!;
    }
    return Color.lerp(AppColors.cyan, AppColors.tealBright, (t - 0.5) * 2)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final phase = animation.value * 2 * math.pi;
    final center = size.center(Offset.zero);

    // Halo de fondo que da profundidad.
    canvas.drawCircle(
      center,
      size.shortestSide * 0.48,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                AppColors.tealBright.withValues(alpha: 0.16),
                AppColors.tealBright.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: center, radius: size.shortestSide * 0.48),
            ),
    );

    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(tilt);

    // Largo limitado para que, ya inclinada, la hélice quepa en la altura de su caja y no
    // invada lo que hay arriba o abajo.
    final length = math.min(
      size.longestSide * 0.92,
      size.height * 0.92 / math.cos(tilt.abs()),
    );
    final amplitude = math.min(size.shortestSide * 0.22, size.width * 0.16);
    final step = length / (rungs - 1);
    final top = -length / 2;
    final dotRadius = (size.shortestSide * 0.022).clamp(3.0, 9.0);

    // Se dibuja de atrás hacia adelante para que los puntos cercanos tapen a los lejanos.
    final points = <({Offset p, double depth, Color color})>[];
    for (var i = 0; i < rungs; i++) {
      final t = i / (rungs - 1);
      final angle = phase + i * 0.52;
      final y = top + i * step;
      final dx = math.sin(angle) * amplitude;
      final depth = math.cos(angle); // 1 = al frente, -1 = al fondo
      final color = _colorAt(t);

      final a = Offset(dx, y);
      final b = Offset(-dx, y);

      // Peldaño: más tenue cuanto más lejos.
      _rung.color = color.withValues(alpha: 0.18 + 0.22 * (1 - depth.abs()));
      canvas.drawLine(a, b, _rung);

      points
        ..add((p: a, depth: depth, color: color))
        ..add((p: b, depth: -depth, color: color));
    }

    points.sort((x, y) => x.depth.compareTo(y.depth));
    for (final (:p, :depth, :color) in points) {
      final front = (depth + 1) / 2; // 0 (fondo) … 1 (frente)
      final r = dotRadius * (0.55 + 0.75 * front);
      if (front > 0.6) {
        _glow.color = color.withValues(alpha: 0.55 * front);
        canvas.drawCircle(p, r * 2.1, _glow);
      }
      _dot.color = color.withValues(alpha: 0.35 + 0.65 * front);
      canvas.drawCircle(p, r, _dot);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_HelixPainter old) =>
      old.rungs != rungs || old.tilt != tilt;
}
