import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../shared/widgets/paged_list_view.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/state_views.dart';
import '../../authentication/domain/document_type.dart';
import '../../patients/domain/patient_profile.dart' show Gender;
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import 'widgets/admin_widgets.dart';

/// Listado de pacientes con búsqueda por nombre, documento o correo.
class AdminPatientsScreen extends ConsumerStatefulWidget {
  const AdminPatientsScreen({super.key});

  @override
  ConsumerState<AdminPatientsScreen> createState() =>
      _AdminPatientsScreenState();
}

class _AdminPatientsScreenState extends ConsumerState<AdminPatientsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final version = ref.watch(adminListsVersionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Pacientes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.adminPatientNew),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Registrar'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.sm,
            ),
            child: AdminSearchField(
              hint: 'Nombre, documento o correo',
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          Expanded(
            child: PagedListView<AdminPatient>(
              key: ValueKey((_query, version)),
              fetch: (page) => ref
                  .read(adminRepositoryProvider)
                  .patients(query: _query, page: page),
              itemBuilder: (_, patient) => _PatientTile(patient: patient),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                96,
              ),
              empty: const MessageView(
                icon: Icons.people_outline_rounded,
                title: 'Sin pacientes',
                message: 'No hay pacientes que coincidan.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientTile extends StatelessWidget {
  const _PatientTile({required this.patient});

  final AdminPatient patient;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.adminPatientEdit(patient.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              InitialsAvatar(
                firstName: patient.firstName,
                lastName: patient.lastName,
                radius: 22,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${patient.documentType.code} ${patient.documentNumber}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      patient.email,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              patient.enabled
                  ? const StatePill.active()
                  : const StatePill.inactive(),
            ],
          ),
        ),
      ),
    );
  }
}

// ===================================================================== formulario

/// Registrar ([patientId] nulo) o editar un paciente.
class AdminPatientFormScreen extends ConsumerWidget {
  const AdminPatientFormScreen({super.key, this.patientId});

  final int? patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AdminPatient?> patient = patientId == null
        ? const AsyncData<AdminPatient?>(null)
        : ref.watch(adminPatientProvider(patientId!));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          patientId == null ? 'Registrar paciente' : 'Editar paciente',
        ),
      ),
      body: AsyncValueView(
        value: patient,
        onRetry: () => ref.invalidate(adminPatientProvider(patientId!)),
        data: (p) => _PatientForm(patient: p),
      ),
    );
  }
}

class _PatientForm extends ConsumerStatefulWidget {
  const _PatientForm({required this.patient});

  final AdminPatient? patient;

  @override
  ConsumerState<_PatientForm> createState() => _PatientFormState();
}

class _PatientFormState extends ConsumerState<_PatientForm> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController();
  late final _password = TextEditingController();
  late final _firstName = TextEditingController(
    text: widget.patient?.firstName,
  );
  late final _lastName = TextEditingController(text: widget.patient?.lastName);
  late final _document = TextEditingController(
    text: widget.patient?.documentNumber,
  );
  late final _phone = TextEditingController(text: widget.patient?.phone);
  late final _eps = TextEditingController(text: widget.patient?.eps);
  late DocumentType _documentType =
      widget.patient?.documentType ?? DocumentType.cc;
  late Gender? _gender = widget.patient?.gender;
  late String? _birthDate = widget.patient?.birthDate;
  late bool _enabled = widget.patient?.enabled ?? true;
  bool _consent = false;
  bool _consentError = false;
  bool _saving = false;

  bool get _creating => widget.patient == null;

  @override
  void dispose() {
    for (final c in [
      _email,
      _password,
      _firstName,
      _lastName,
      _document,
      _phone,
      _eps,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = _birthDate == null
        ? DateTime(now.year - 30)
        : DateTime.parse(_birthDate!);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now.subtract(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _birthDate = Formatters.isoDate(picked));
    }
  }

  Future<void> _save() async {
    final valid = _form.currentState!.validate();
    setState(() => _consentError = _creating && !_consent);
    if (!valid || _consentError) return;

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(adminRepositoryProvider)
          .savePatient(
            PatientForm(
              email: _email.text.trim(),
              password: _password.text,
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              documentType: _documentType,
              documentNumber: _document.text.trim(),
              phone: _phone.text.trim(),
              birthDate: _birthDate,
              gender: _gender,
              eps: _eps.text.trim(),
              enabled: _enabled,
              consentObtained: _consent,
            ),
            id: widget.patient?.id,
          );
      invalidateAdmin(ref);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _creating ? 'Paciente registrado.' : 'Cambios guardados.',
          ),
        ),
      );
      router.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          if (_creating) ...[
            _section(context, 'Cuenta de acceso'),
            AppTextField(
              label: 'Correo',
              controller: _email,
              prefixIcon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Contraseña temporal',
              controller: _password,
              prefixIcon: Icons.lock_outline_rounded,
              obscure: true,
              validator: Validators.password,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          _section(context, 'Identificación'),
          AppTextField(
            label: 'Nombres',
            controller: _firstName,
            validator: (v) => Validators.name(v, 'El nombre'),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Apellidos',
            controller: _lastName,
            validator: (v) => Validators.name(v, 'El apellido'),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<DocumentType>(
            initialValue: _documentType,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Tipo de documento',
              prefixIcon: Icon(Icons.badge_outlined),
            ),
            items: [
              for (final t in DocumentType.values)
                DropdownMenuItem(value: t, child: Text(t.label)),
            ],
            onChanged: (t) =>
                setState(() => _documentType = t ?? _documentType),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            label: 'Número de documento',
            controller: _document,
            prefixIcon: Icons.numbers_rounded,
            validator: Validators.document,
          ),
          if (!_creating)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Corrige el documento solo con soporte del paciente; '
                'el cambio queda auditado.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          _section(context, 'Contacto y datos básicos'),
          AppTextField(
            label: 'Teléfono (opcional)',
            controller: _phone,
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9+]')),
            ],
            validator: Validators.optionalPhone,
          ),
          const SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: _pickBirthDate,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Fecha de nacimiento (opcional)',
                prefixIcon: Icon(Icons.cake_outlined),
              ),
              child: Text(
                _birthDate == null ? '—' : Formatters.longDate(_birthDate!),
              ),
            ),
          ),
          if (!_creating) ...[
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<Gender>(
              initialValue: _gender,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Género (opcional)',
                prefixIcon: Icon(Icons.wc_rounded),
              ),
              items: [
                for (final g in Gender.values)
                  DropdownMenuItem(value: g, child: Text(g.label)),
              ],
              onChanged: (g) => setState(() => _gender = g),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'EPS (opcional)',
              controller: _eps,
              prefixIcon: Icons.health_and_safety_outlined,
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              margin: EdgeInsets.zero,
              child: SwitchListTile(
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
                title: const Text('Cuenta activa'),
                subtitle: const Text(
                  'Si la desactivas se cierran sus sesiones y no podrá '
                  'ingresar. Su historial se conserva.',
                ),
              ),
            ),
          ],
          if (_creating) ...[
            const SizedBox(height: AppSpacing.lg),
            Card(
              margin: EdgeInsets.zero,
              child: CheckboxListTile(
                value: _consent,
                onChanged: (v) => setState(() {
                  _consent = v ?? false;
                  _consentError = false;
                }),
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'El paciente autorizó el tratamiento de sus datos personales',
                ),
                subtitle: Text(
                  'Requerido por la Ley 1581 de 2012.',
                  style: TextStyle(
                    color: _consentError
                        ? AppColors.error
                        : AppColors.textMuted,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: _creating ? 'Registrar paciente' : 'Guardar cambios',
            icon: Icons.check_rounded,
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }

  static Widget _section(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: AppColors.primary),
    ),
  );
}
