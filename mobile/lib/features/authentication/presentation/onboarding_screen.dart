import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/components/brand_logo.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
}

const _pages = [
  _OnboardingPage(
    icon: Icons.medical_services_rounded,
    color: AppColors.primary,
    title: 'Encuentra a tu especialista',
    body: 'Explora especialidades y médicos, y consulta su disponibilidad en tiempo real.',
  ),
  _OnboardingPage(
    icon: Icons.event_available_rounded,
    color: AppColors.teal,
    title: 'Reserva en segundos',
    body: 'Elige fecha y hora en el calendario. Tu turno queda asegurado, sin filas ni llamadas.',
  ),
  _OnboardingPage(
    icon: Icons.notifications_active_rounded,
    color: AppColors.primaryDark,
    title: 'No olvides ninguna cita',
    body: 'Recibe confirmaciones y recordatorios. Tus datos se protegen conforme a la Ley 1581 de 2012.',
  ),
];

/// Presentación inicial (solo la primera vez que se abre la app).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(appPreferencesProvider).markOnboardingSeen();
    if (mounted) {
      context.go(AppRoutes.login);
    }
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        // En tablet o computador el contenido no se estira de borde a borde.
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedOpacity(
                      opacity: _isLast ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: _isLast ? null : _finish,
                        child: const Text('Omitir'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _pages.length,
                      onPageChanged: (i) => setState(() => _index = i),
                      itemBuilder: (context, i) {
                        final page = _pages[i];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _Illustration(page: page, useEmblem: i == 0),
                            const SizedBox(height: AppSpacing.xxl),
                            Text(
                              page.title,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              page.body,
                              style: textTheme.bodyLarge?.copyWith(
                                color: AppColors.textMuted,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: i == _index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _index
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: _next,
                    child: Text(_isLast ? 'Comenzar' : 'Siguiente'),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ilustración de cada página: círculos concéntricos con el degradado de la marca y
/// pequeños íconos flotantes. La primera página muestra el emblema de MediTurno.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.page, required this.useEmblem});

  final _OnboardingPage page;
  final bool useEmblem;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 260,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  page.color.withValues(alpha: 0.14),
                  page.color.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
          Container(
            width: 176,
            height: 176,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: AppColors.softShadow(0.12),
            ),
            padding: const EdgeInsets.all(28),
            child: useEmblem
                ? const FittedBox(child: BrandLogo(size: 100, showName: false))
                : ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (rect) =>
                        AppColors.brandGradient.createShader(rect),
                    child: Icon(page.icon, size: 96, color: Colors.white),
                  ),
          ),
          const Positioned(
            top: 18,
            left: 24,
            child: _Bubble(Icons.favorite_rounded, AppColors.error),
          ),
          const Positioned(
            top: 40,
            right: 16,
            child: _Bubble(Icons.schedule_rounded, AppColors.teal),
          ),
          const Positioned(
            bottom: 20,
            left: 40,
            child: _Bubble(Icons.verified_user_rounded, AppColors.brandBlue),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        boxShadow: AppColors.softShadow(0.10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}
