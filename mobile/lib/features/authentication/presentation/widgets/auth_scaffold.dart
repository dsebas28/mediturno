import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/components/brand_logo.dart';
import '../../../../shared/components/dna_helix.dart';

/// Pantallas de acceso (login, registro, recuperación) con la identidad oscura de MediTurno:
/// hélice de ADN animada, titular con degradado y el formulario en una tarjeta translúcida.
///
/// * Celular: hélice arriba, titular y formulario debajo.
/// * Tablet / computador (≥ 900 px): dos columnas, la marca a la izquierda y el formulario a la
///   derecha, centrado y con ancho máximo.
///
/// [compact] reduce la cabecera en formularios largos (registro) para que el usuario vea los
/// campos de inmediato.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.showBack = false,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool showBack;
  final bool compact;

  static const double _wideBreakpoint = 900;

  @override
  Widget build(BuildContext context) {
    final theme = AppTheme.auth(Theme.of(context));
    // Íconos claros en la barra de estado: sobre el fondo oscuro, la hora y la batería se leen.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.authBackground,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Theme(
        data: theme,
        child: Scaffold(
          backgroundColor: AppColors.authBackground,
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.authBackgroundTop, AppColors.authBackground],
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) =>
                  constraints.maxWidth >= _wideBreakpoint
                  ? _WideLayout(scaffold: this)
                  : _NarrowLayout(scaffold: this),
            ),
          ),
        ),
      ),
    );
  }
}

// ===================================================================== celular

class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout({required this.scaffold});

  final AuthScaffold scaffold;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final helixHeight = scaffold.compact || scaffold.showBack
        ? (height * 0.16).clamp(110.0, 150.0)
        : (height * 0.23).clamp(150.0, 260.0);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.sm,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(showBack: scaffold.showBack),
                SizedBox(height: helixHeight, child: const DnaHelix()),
                if (!scaffold.compact) ...[
                  const _Headline(fontSize: 38),
                  const SizedBox(height: AppSpacing.xl),
                ],
                _FormCard(scaffold: scaffold),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ===================================================================== tablet / computador

class _WideLayout extends StatelessWidget {
  const _WideLayout({required this.scaffold});

  final AuthScaffold scaffold;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Row(
        children: [
          Expanded(
            flex: 11,
            // La hélice ocupa todo el alto de la columna, a la derecha y detrás del texto: se ve
            // grande aunque la pantalla sea baja (celular en horizontal).
            child: Stack(
              children: [
                const Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  width: 340,
                  child: DnaHelix(rungs: 18),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TopBar(showBack: scaffold.showBack),
                      const Spacer(),
                      const _Headline(fontSize: 54),
                      const SizedBox(height: AppSpacing.lg),
                      const _Highlights(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 9,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _FormCard(scaffold: scaffold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===================================================================== piezas

class _TopBar extends StatelessWidget {
  const _TopBar({required this.showBack});

  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          if (showBack) ...[
            IconButton(
              tooltip: 'Volver',
              onPressed: () => context.pop(),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.white.withValues(alpha: 0.06),
                foregroundColor: AppColors.white,
              ),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const SizedBox(width: AppSpacing.md),
          ],
          const _BrandChip(),
        ],
      ),
    );
  }
}

/// Emblema sobre un círculo claro + nombre: la marca reconocible sobre fondo oscuro.
class _BrandChip extends StatelessWidget {
  const _BrandChip();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: const BrandEmblem(height: 26),
        ),
        const SizedBox(width: AppSpacing.sm),
        const BrandWordmark(fontSize: 19, light: true, showSwoosh: false),
      ],
    );
  }
}

/// "Tu salud, / a tiempo." — el lema de MediTurno, con la segunda línea en degradado.
class _Headline extends StatelessWidget {
  const _Headline({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: fontSize,
      height: 1.05,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      color: AppColors.white,
    );
    return Semantics(
      header: true,
      label: 'Tu salud, a tiempo.',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tu salud,', style: style),
            ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: AppColors.vitalGradient.createShader,
              child: Text('a tiempo.', style: style),
            ),
          ],
        ),
      ),
    );
  }
}

/// Beneficios reales del sistema (solo en pantallas anchas, donde hay espacio).
class _Highlights extends StatelessWidget {
  const _Highlights();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.event_available_rounded, 'Reserva en segundos'),
      (Icons.notifications_active_outlined, 'Recordatorios automáticos'),
      (Icons.verified_user_outlined, 'Datos protegidos (Ley 1581)'),
    ];
    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (icon, label) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppColors.tealBright, size: 20),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.authMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Tarjeta translúcida del formulario, con una entrada suave (desliza y aparece).
class _FormCard extends StatelessWidget {
  const _FormCard({required this.scaffold});

  final AuthScaffold scaffold;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 24),
          child: child,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.authCard.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.authBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              scaffold.title,
              style: textTheme.titleLarge?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              scaffold.subtitle,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.authMuted),
            ),
            const SizedBox(height: AppSpacing.xl),
            scaffold.child,
          ],
        ),
      ),
    );
  }
}

/// Mensaje de error destacado sobre el formulario (aparece con una transición suave).
class FormErrorBanner extends StatelessWidget {
  const FormErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(message),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        builder: (context, t, child) => Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * -6),
            child: child,
          ),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.lg),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: error.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: error.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline_rounded, color: error, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(message, style: TextStyle(color: error)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
