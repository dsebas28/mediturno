import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../authentication/presentation/widgets/auth_scaffold.dart';
import '../data/patients_repository.dart';
import '../domain/patient_profile.dart';

class EditPatientProfileScreen extends ConsumerWidget {
  const EditPatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myPatientProfileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Editar datos personales')),
      body: AsyncValueView(
        value: profile,
        onRetry: () => ref.invalidate(myPatientProfileProvider),
        data: (p) => _EditForm(profile: p),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.profile});

  final PatientProfile profile;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  final _formKey = GlobalKey<FormState>();
  late final _firstName = TextEditingController(text: widget.profile.firstName);
  late final _lastName = TextEditingController(text: widget.profile.lastName);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _eps = TextEditingController(text: widget.profile.eps);
  late final _emergencyName = TextEditingController(
    text: widget.profile.emergencyContactName,
  );
  late final _emergencyPhone = TextEditingController(
    text: widget.profile.emergencyContactPhone,
  );
  late DateTime? _birthDate = widget.profile.birthDate == null
      ? null
      : DateTime.parse(widget.profile.birthDate!);
  late Gender? _gender = widget.profile.gender;

  bool _saving = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    for (final c in [
      _firstName,
      _lastName,
      _phone,
      _eps,
      _emergencyName,
      _emergencyPhone,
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
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _fieldErrors = const {};
    });
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(patientsRepositoryProvider)
          .updateMyProfile(
            UpdatePatientProfile(
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              phone: _text(_phone),
              birthDate: _birthDate == null
                  ? null
                  : Formatters.isoDate(_birthDate!),
              gender: _gender,
              eps: _text(_eps),
              emergencyContactName: _text(_emergencyName),
              emergencyContactPhone: _text(_emergencyPhone),
            ),
          );
      ref.invalidate(myPatientProfileProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Datos actualizados.')));
      context.pop();
    } on ApiException catch (e) {
      setState(() {
        _error = e.message;
        _fieldErrors = e.fieldErrors;
      });
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: AppSpacing.lg);
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          if (_error != null) FormErrorBanner(message: _error!),
          Text(
            'Documento: ${widget.profile.documentType.code} ${widget.profile.documentNumber} '
            '(no editable)',
            style: const TextStyle(color: AppColors.textMuted),
          ),
          gap,
          AppTextField(
            label: 'Nombres',
            controller: _firstName,
            validator: (v) => Validators.name(v, 'El nombre'),
            errorText: _fieldErrors['firstName'],
          ),
          gap,
          AppTextField(
            label: 'Apellidos',
            controller: _lastName,
            validator: (v) => Validators.name(v, 'El apellido'),
            errorText: _fieldErrors['lastName'],
          ),
          gap,
          AppTextField(
            label: 'Teléfono',
            controller: _phone,
            keyboardType: TextInputType.phone,
            validator: Validators.optionalPhone,
            errorText: _fieldErrors['phone'],
          ),
          gap,
          InkWell(
            onTap: _pickBirthDate,
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Fecha de nacimiento',
                prefixIcon: Icon(Icons.cake_outlined),
              ),
              child: Text(
                _birthDate == null
                    ? 'Sin definir'
                    : Formatters.shortDate(_birthDate!),
              ),
            ),
          ),
          gap,
          DropdownButtonFormField<Gender?>(
            isExpanded: true,
            initialValue: _gender,
            decoration: const InputDecoration(labelText: 'Género'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Sin definir')),
              for (final g in Gender.values)
                DropdownMenuItem(value: g, child: Text(g.label)),
            ],
            onChanged: (v) => setState(() => _gender = v),
          ),
          gap,
          AppTextField(label: 'EPS', controller: _eps, maxLength: 100),
          gap,
          AppTextField(
            label: 'Contacto de emergencia',
            controller: _emergencyName,
            maxLength: 120,
          ),
          gap,
          AppTextField(
            label: 'Teléfono de emergencia',
            controller: _emergencyPhone,
            keyboardType: TextInputType.phone,
            validator: Validators.optionalPhone,
            errorText: _fieldErrors['emergencyContactPhone'],
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: 'Guardar cambios',
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
