import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_button.dart';
import '../data/models/auth_models.dart';
import '../domain/document_type.dart';
import 'auth_controller.dart';
import 'widgets/auth_scaffold.dart';

/// Registro de pacientes con autorización expresa de tratamiento de datos (Ley 1581 de 2012).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _document = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _birthDateText = TextEditingController();

  DocumentType _documentType = DocumentType.cc;
  DateTime? _birthDate;
  bool _consent = false;
  bool _consentError = false;
  bool _loading = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    for (final c in [
      _firstName,
      _lastName,
      _document,
      _phone,
      _email,
      _password,
      _confirm,
      _birthDateText,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: now.subtract(const Duration(days: 1)),
      helpText: 'Fecha de nacimiento',
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _birthDateText.text = DateFormat.yMMMd('es_CO').format(picked);
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _fieldErrors = const {};
      _consentError = !_consent;
    });
    final valid = _formKey.currentState!.validate();
    if (!valid || !_consent) {
      return;
    }
    setState(() => _loading = true);
    try {
      await ref
          .read(authControllerProvider)
          .register(
            RegisterRequest(
              email: _email.text.trim(),
              password: _password.text,
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              documentType: _documentType,
              documentNumber: _document.text.trim(),
              phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
              birthDate: _birthDate == null
                  ? null
                  : DateFormat('yyyy-MM-dd').format(_birthDate!),
              acceptPrivacyPolicy: _consent,
            ),
          );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _fieldErrors = e.fieldErrors;
        });
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.lg);
    return AuthScaffold(
      showBack: true,
      compact: true,
      title: 'Crea tu cuenta',
      subtitle: 'Regístrate como paciente para reservar citas en minutos.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) FormErrorBanner(message: _error!),
            AppTextField(
              label: 'Nombres',
              controller: _firstName,
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.givenName],
              validator: (v) => Validators.name(v, 'El nombre'),
              errorText: _fieldErrors['firstName'],
            ),
            gap,
            AppTextField(
              label: 'Apellidos',
              controller: _lastName,
              prefixIcon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.familyName],
              validator: (v) => Validators.name(v, 'El apellido'),
              errorText: _fieldErrors['lastName'],
            ),
            gap,
            DropdownButtonFormField<DocumentType>(
              initialValue: _documentType,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Tipo de documento',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              items: [
                for (final t in DocumentType.values)
                  DropdownMenuItem(
                    value: t,
                    child: Text('${t.code} · ${t.label}'),
                  ),
              ],
              onChanged: (v) =>
                  setState(() => _documentType = v ?? _documentType),
            ),
            gap,
            AppTextField(
              label: 'Número de documento',
              controller: _document,
              prefixIcon: Icons.numbers_rounded,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.next,
              validator: Validators.document,
              errorText: _fieldErrors['documentNumber'],
              maxLength: 20,
            ),
            gap,
            AppTextField(
              label: 'Teléfono (opcional)',
              controller: _phone,
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: Validators.optionalPhone,
              errorText: _fieldErrors['phone'],
            ),
            gap,
            TextFormField(
              controller: _birthDateText,
              readOnly: true,
              onTap: _pickBirthDate,
              decoration: InputDecoration(
                labelText: 'Fecha de nacimiento (opcional)',
                prefixIcon: const Icon(Icons.cake_outlined),
                errorText: _fieldErrors['birthDate'],
              ),
            ),
            gap,
            AppTextField(
              label: 'Correo electrónico',
              controller: _email,
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
              errorText: _fieldErrors['email'],
            ),
            gap,
            AppTextField(
              label: 'Contraseña',
              hint: Validators.passwordRule,
              controller: _password,
              prefixIcon: Icons.lock_outline_rounded,
              obscure: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              validator: Validators.password,
              errorText: _fieldErrors['password'],
            ),
            gap,
            AppTextField(
              label: 'Confirmar contraseña',
              controller: _confirm,
              prefixIcon: Icons.lock_outline_rounded,
              obscure: true,
              textInputAction: TextInputAction.done,
              validator: Validators.confirmPassword(() => _password.text),
            ),
            const SizedBox(height: AppSpacing.md),
            _ConsentTile(
              value: _consent,
              showError: _consentError,
              onChanged: (v) => setState(() {
                _consent = v;
                if (v) _consentError = false;
              }),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Crear cuenta',
              loading: _loading,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _ConsentTile extends StatelessWidget {
  const _ConsentTile({
    required this.value,
    required this.showError,
    required this.onChanged,
  });

  final bool value;
  final bool showError;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              isError: showError,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Wrap(
                  children: [
                    const Text(
                      'Autorizo el tratamiento de mis datos personales según la ',
                    ),
                    GestureDetector(
                      onTap: () => context.push(AppRoutes.privacyPolicy),
                      child: const Text(
                        'política de tratamiento de datos',
                        style: TextStyle(
                          color: AppColors.lime,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.lime,
                        ),
                      ),
                    ),
                    const Text(' (Ley 1581 de 2012).'),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (showError)
          const Padding(
            padding: EdgeInsets.only(left: 12),
            child: Text(
              'Debes aceptar la política de tratamiento de datos para continuar',
              style: TextStyle(color: AppColors.authError, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
