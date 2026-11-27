import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Ruta del emblema de la marca (calendario + estetoscopio + cruz), recortado del logo oficial.
const String kBrandEmblem = 'assets/branding/emblem.png';

/// Proporción ancho/alto del emblema recortado.
const double _emblemAspect = 940 / 665;

/// Emblema decodificado al tamaño en que se muestra (`cacheWidth`): el PNG original mide
/// 940 × 665 y decodificarlo completo en cada pantalla gasta memoria y tiempo sin mejorar la nitidez.
class BrandEmblem extends StatelessWidget {
  const BrandEmblem({super.key, required this.height, this.semanticLabel});

  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final width = height * _emblemAspect;
    final pixels = (width * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Image.asset(
      kBrandEmblem,
      height: height,
      width: width,
      cacheWidth: math.min(pixels, 940),
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}

/// Logo estático: emblema + palabra "MediTurno" + subrayado curvo, como el logo oficial.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 72,
    this.showName = true,
    this.light = false,
  });

  /// Alto del emblema.
  final double size;
  final bool showName;

  /// Variante para fondos oscuros: palabra en blanco.
  final bool light;

  @override
  Widget build(BuildContext context) {
    final emblem = BrandEmblem(height: size, semanticLabel: 'MediTurno');
    if (!showName) return emblem;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        emblem,
        SizedBox(height: size * 0.12),
        BrandWordmark(fontSize: size * 0.42, light: light),
      ],
    );
  }
}

/// Palabra "MediTurno": "Medi" en azul marino y "Turno" en turquesa, con subrayado curvo.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({
    super.key,
    this.fontSize = 32,
    this.light = false,
    this.lettersProgress = 1,
    this.swooshProgress = 1,
    this.showSwoosh = true,
  });

  final double fontSize;
  final bool light;

  /// Sin subrayado: versión compacta para barras y encabezados pequeños.
  final bool showSwoosh;

  /// 0→1: cuántas letras se ven (animación de entrada letra a letra).
  final double lettersProgress;

  /// 0→1: cuánto del subrayado está dibujado.
  final double swooshProgress;

  static const _word = 'MediTurno';

  @override
  Widget build(BuildContext context) {
    final medi = light ? Colors.white : AppColors.navy;
    final turno = light ? const Color(0xFF7FE7E1) : AppColors.teal;
    final style = TextStyle(
      fontFamily: 'Poppins',
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -fontSize * 0.02,
      height: 1.05,
    );
    const count = _word.length;
    // scaleDown: con letra grande (accesibilidad) o pantallas angostas se reduce en vez de desbordarse.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < count; i++)
                _AnimatedLetter(
                  letter: _word[i],
                  style: style.copyWith(color: i < 4 ? medi : turno),
                  // Cada letra entra en su propio tramo del progreso, con solapamiento
                  progress: ((lettersProgress * (count + 2) - i) / 3).clamp(
                    0.0,
                    1.0,
                  ),
                  rise: fontSize * 0.45,
                ),
            ],
          ),
          if (showSwoosh)
            SizedBox(
              width: fontSize * 4.6,
              height: fontSize * 0.36,
              child: CustomPaint(
                painter: _SwooshPainter(swooshProgress, light: light),
              ),
            ),
        ],
      ),
    );
  }
}

class _AnimatedLetter extends StatelessWidget {
  const _AnimatedLetter({
    required this.letter,
    required this.style,
    required this.progress,
    required this.rise,
  });

  final String letter;
  final TextStyle style;
  final double progress;
  final double rise;

  @override
  Widget build(BuildContext context) {
    final eased = Curves.easeOutBack.transform(progress);
    return Opacity(
      opacity: progress,
      child: Transform.translate(
        offset: Offset(0, (1 - eased) * rise),
        child: Text(letter, style: style),
      ),
    );
  }
}

/// Subrayado curvo turquesa del logo, que se dibuja de izquierda a derecha.
class _SwooshPainter extends CustomPainter {
  _SwooshPainter(this.progress, {required this.light});

  final double progress;
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.04, size.height * 0.85)
      ..quadraticBezierTo(
        size.width * 0.5,
        -size.height * 0.15,
        size.width * 0.96,
        size.height * 0.75,
      );
    final metric = path.computeMetrics().first;
    final partial = metric.extractPath(0, metric.length * progress);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(2, size.height * 0.22)
      ..shader = LinearGradient(
        colors: light
            ? [Colors.white.withValues(alpha: 0.2), Colors.white]
            : [
                AppColors.teal.withValues(alpha: 0.25),
                AppColors.teal,
                AppColors.brandBlue,
              ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(partial, paint);
  }

  @override
  bool shouldRepaint(_SwooshPainter old) =>
      old.progress != progress || old.light != light;
}

/// Logo animado para el splash. Secuencia (≈2 s, una sola vez):
///  1. el emblema entra con rebote, leve giro y desenfoque que se aclara;
///  2. ondas turquesa se expanden desde el centro (pulso);
///  3. un destello de luz recorre el emblema en diagonal;
///  4. "MediTurno" aparece letra por letra;
///  5. se dibuja el subrayado curvo y aparece el lema.
class AnimatedBrandLogo extends StatefulWidget {
  const AnimatedBrandLogo({
    super.key,
    this.size = 120,
    this.tagline,
    this.duration = const Duration(milliseconds: 2000),
    this.onCompleted,
  });

  final double size;
  final String? tagline;
  final Duration duration;

  /// Se llama cuando la animación termina (con una breve pausa para que se lea el lema).
  final VoidCallback? onCompleted;

  @override
  State<AnimatedBrandLogo> createState() => _AnimatedBrandLogoState();
}

class _AnimatedBrandLogoState extends State<AnimatedBrandLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration)
        ..forward().whenComplete(() async {
          await Future<void>.delayed(const Duration(milliseconds: 250));
          if (mounted) widget.onCompleted?.call();
        });

  double _segment(double begin, double end, [Curve curve = Curves.linear]) =>
      curve.transform(((_c.value - begin) / (end - begin)).clamp(0.0, 1.0));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    final emblemWidth = size * _emblemAspect;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final entry = _segment(0, 0.42, Curves.elasticOut);
        final fade = _segment(0, 0.25);
        final blur = (1 - _segment(0, 0.3)) * 8;
        final rings = _segment(0.18, 0.75, Curves.easeOut);
        final shine = _segment(0.38, 0.72, Curves.easeInOut);
        final letters = _segment(0.45, 0.85);
        final swoosh = _segment(0.7, 0.95, Curves.easeOutCubic);
        final tagline = _segment(0.82, 1);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: emblemWidth * 1.5,
              height: size * 1.45,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Ondas de pulso
                  for (var i = 0; i < 3; i++)
                    _Ring(
                      progress: ((rings * 1.6) - i * 0.3).clamp(0.0, 1.0),
                      maxSize: emblemWidth * 1.45,
                    ),
                  // Emblema con entrada elástica, giro y destello
                  Opacity(
                    opacity: fade,
                    child: Transform.rotate(
                      angle: (1 - entry) * -0.14,
                      child: Transform.scale(
                        scale: 0.55 + entry * 0.45,
                        // El desenfoque solo existe mientras es visible: una capa de filtro
                        // con sigma 0 sigue costando en cada cuadro.
                        child: _maybeBlur(
                          blur,
                          _Shine(
                            progress: shine,
                            child: BrandEmblem(height: size),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BrandWordmark(
              fontSize: size * 0.36,
              lettersProgress: letters,
              swooshProgress: swoosh,
            ),
            if (widget.tagline != null) ...[
              SizedBox(height: size * 0.06),
              Opacity(
                opacity: tagline,
                child: Transform.translate(
                  offset: Offset(0, (1 - tagline) * 8),
                  child: Text(
                    widget.tagline!,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: size * 0.13,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Onda circular que crece y se desvanece.
class _Ring extends StatelessWidget {
  const _Ring({required this.progress, required this.maxSize});

  final double progress;
  final double maxSize;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0 || progress >= 1) return const SizedBox.shrink();
    final d = maxSize * (0.35 + progress * 0.65);
    return Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.teal.withValues(alpha: (1 - progress) * 0.45),
          width: 2 + (1 - progress) * 4,
        ),
        gradient: RadialGradient(
          colors: [
            AppColors.tealBright.withValues(alpha: (1 - progress) * 0.10),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

/// Banda de luz diagonal que cruza el contenido (solo sobre los píxeles visibles).
Widget _maybeBlur(double sigma, Widget child) => sigma < 0.05
    ? child
    : ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: child,
      );

class _Shine extends StatelessWidget {
  const _Shine({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (progress <= 0 || progress >= 1) return child;
    final center = -0.6 + progress * 2.2;
    return ShaderMask(
      blendMode: BlendMode.srcATop,
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: 0.75),
          Colors.transparent,
        ],
        stops: [
          (center - 0.15).clamp(0.0, 1.0),
          center.clamp(0.0, 1.0),
          (center + 0.15).clamp(0.0, 1.0),
        ],
      ).createShader(rect),
      child: child,
    );
  }
}
