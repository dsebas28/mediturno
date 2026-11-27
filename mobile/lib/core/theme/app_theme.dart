import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Tema Material 3 de MediTurno: paleta del logo, tipografía Poppins y superficies suaves.
abstract final class AppTheme {
  static const String fontFamily = 'Poppins';

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.brandBlue)
        .copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.white,
          primaryContainer: AppColors.primarySoft,
          onPrimaryContainer: AppColors.navy,
          secondary: AppColors.teal,
          onSecondary: AppColors.white,
          secondaryContainer: AppColors.tealSoft,
          onSecondaryContainer: const Color(0xFF015A62),
          surface: AppColors.white,
          onSurface: AppColors.text,
          onSurfaceVariant: AppColors.textMuted,
          outline: AppColors.border,
          outlineVariant: AppColors.border,
          error: AppColors.error,
          surfaceTint: Colors.transparent,
        );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
    );
    final t = base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    );
    final textTheme = t.copyWith(
      headlineLarge: t.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineMedium: t.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineSmall: t.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: t.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: t.bodyLarge?.copyWith(height: 1.4),
      bodyMedium: t.bodyMedium?.copyWith(height: 1.4),
      labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );

    final roundedMd = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 20),
      ),
      // Tarjetas flotantes con sombra suave (en vez de bordes planos)
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 3,
        shadowColor: AppColors.navy.withValues(alpha: 0.10),
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 18,
        ),
        border: inputBorder(AppColors.border),
        enabledBorder: inputBorder(AppColors.border),
        focusedBorder: inputBorder(AppColors.primary, 1.8),
        errorBorder: inputBorder(AppColors.error),
        focusedErrorBorder: inputBorder(AppColors.error, 1.8),
        labelStyle: const TextStyle(color: AppColors.textMuted),
        prefixIconColor: AppColors.textMuted,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: roundedMd,
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          shape: roundedMd,
          side: const BorderSide(color: AppColors.border, width: 1.4),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        height: 70,
        indicatorColor: AppColors.primarySoft,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: fontFamily,
            fontSize: 11.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.textMuted,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        side: const BorderSide(color: AppColors.border),
        // Color explícito: sin él la etiqueta hereda un color claro y queda invisible sobre blanco.
        labelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w500,
          color: AppColors.text,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
        checkmarkColor: AppColors.primary,
        selectedColor: AppColors.primarySoft,
        backgroundColor: AppColors.white,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: AppColors.primary,
          selectedForegroundColor: AppColors.white,
          backgroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.border),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.primary,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: AppColors.text,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
        shape: roundedMd,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          // iOS conserva su transición nativa por defecto.
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  /// Tema oscuro de las pantallas de acceso (login, registro, recuperación). Los mismos
  /// widgets (`AppTextField`, `PrimaryButton`) adoptan el estilo sin cambiar su lógica.
  static ThemeData auth(ThemeData light) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: color, width: width),
        );

    final textTheme = light.textTheme.apply(
      bodyColor: AppColors.white,
      displayColor: AppColors.white,
    );

    return light.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.authBackground,
      colorScheme: light.colorScheme.copyWith(
        brightness: Brightness.dark,
        primary: AppColors.tealBright,
        onPrimary: AppColors.authBackground,
        surface: AppColors.authCard,
        onSurface: AppColors.white,
        onSurfaceVariant: AppColors.authMuted,
        error: AppColors.authError,
        outline: AppColors.authBorder,
      ),
      textTheme: textTheme,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.cyan,
        selectionColor: AppColors.cyan.withValues(alpha: 0.3),
        selectionHandleColor: AppColors.cyan,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.authField,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 18,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        border: border(AppColors.authBorder),
        enabledBorder: border(AppColors.authBorder),
        disabledBorder: border(AppColors.authBorder.withValues(alpha: 0.5)),
        focusedBorder: border(AppColors.cyan, 1.6),
        errorBorder: border(AppColors.authError.withValues(alpha: 0.8)),
        focusedErrorBorder: border(AppColors.authError, 1.6),
        labelStyle: const TextStyle(
          color: AppColors.authLabel,
          fontWeight: FontWeight.w600,
        ),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.error)
                ? AppColors.authError
                : states.contains(WidgetState.focused)
                ? AppColors.cyan
                : AppColors.authLabel,
          ),
        ),
        hintStyle: const TextStyle(color: AppColors.authMuted),
        errorStyle: const TextStyle(color: AppColors.authError),
        prefixIconColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? AppColors.cyan
              : AppColors.authMuted,
        ),
        suffixIconColor: AppColors.authMuted,
      ),
      // Botón principal con el degradado "vital" y texto oscuro (contraste AA sobre lima/cian).
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: Colors.transparent,
              foregroundColor: AppColors.authBackground,
              disabledBackgroundColor: Colors.transparent,
              disabledForegroundColor: AppColors.authBackground.withValues(
                alpha: 0.7,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              elevation: 0,
              textStyle: const TextStyle(
                fontFamily: fontFamily,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ).copyWith(
              backgroundBuilder: (context, states, child) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.vitalGradient,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cyan.withValues(
                        alpha: states.contains(WidgetState.pressed)
                            ? 0.15
                            : 0.28,
                      ),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Opacity(
                  opacity: states.contains(WidgetState.disabled) ? 0.75 : 1,
                  child: child,
                ),
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lime,
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          foregroundColor: AppColors.white,
          side: const BorderSide(color: AppColors.authBorder, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        side: const BorderSide(color: AppColors.authMuted, width: 1.5),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.tealBright
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(AppColors.authBackground),
      ),
      dropdownMenuTheme: const DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(AppColors.authCard),
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.white),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.authBackground,
      ),
    );
  }
}
