import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import 'auth_controller.dart';
import 'widgets/auth_scaffold.dart';

/// Recuperación en dos pasos: (1) pedir el código por correo, (2) escribirlo con la nueva clave.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _codeSent = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_email, _code, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _run(
    GlobalKey<FormState> form,
    Future<void> Function() action,
  ) async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);
    if (!form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await action();
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendCode() => _run(_emailForm, () async {
    await ref.read(authControllerProvider).requestPasswordReset(_email.text);
    if (mounted) setState(() => _codeSent = true);
  });

  Future<void> _reset() => _run(_resetForm, () async {
    await ref
        .read(authControllerProvider)
        .resetPassword(_code.text, _password.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Contraseña actualizada. Ya puedes iniciar sesión.'),
      ),
    );
    context.go(AppRoutes.login);
  });

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      title: _codeSent ? 'Revisa tu correo' : 'Recupera tu contraseña',
      subtitle: _codeSent
          ? 'Si ${_email.text.trim()} está registrado, te enviamos un código. '
                'Vence en 30 minutos.'
          : 'Escribe el correo de tu cuenta y te enviaremos un código de verificación.',
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _codeSent ? _buildResetStep() : _buildEmailStep(),
      ),
    );
  }

  Widget _buildEmailStep() {
    return Form(
      key: _emailForm,
      child: Column(
        key: const ValueKey('email-step'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) FormErrorBanner(message: _error!),
          AppTextField(
            label: 'Correo electrónico',
            controller: _email,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onFieldSubmitted: (_) => _sendCode(),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Enviar código',
            loading: _loading,
            onPressed: _sendCode,
          ),
        ],
      ),
    );
  }

  Widget _buildResetStep() {
    return Form(
      key: _resetForm,
      child: Column(
        key: const ValueKey('reset-step'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) FormErrorBanner(message: _error!),
          AppTextField(
            label: 'Código de verificación',
            hint: 'XXXXX-XXXXX',
            controller: _code,
            prefixIcon: Icons.pin_outlined,
            textInputAction: TextInputAction.next,
            validator: Validators.resetCode,
            maxLength: 11,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Nueva contraseña',
            hint: Validators.passwordRule,
            controller: _password,
            prefixIcon: Icons.lock_outline_rounded,
            obscure: true,
            textInputAction: TextInputAction.next,
            validator: Validators.password,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Confirmar contraseña',
            controller: _confirm,
            prefixIcon: Icons.lock_outline_rounded,
            obscure: true,
            textInputAction: TextInputAction.done,
            validator: Validators.confirmPassword(() => _password.text),
            onFieldSubmitted: (_) => _reset(),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Restablecer contraseña',
            loading: _loading,
            onPressed: _reset,
          ),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: _loading
                ? null
                : () => setState(() => _codeSent = false),
            child: const Text('Usar otro correo o reenviar código'),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Al restablecer la contraseña se cerrarán tus sesiones abiertas en otros dispositivos.',
            style: TextStyle(color: AppColors.authMuted, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
