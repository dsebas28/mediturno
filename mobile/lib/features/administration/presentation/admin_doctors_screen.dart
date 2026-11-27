import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../shared/widgets/paged_list_view.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import 'widgets/admin_widgets.dart';

/// Listado de médicos (activos e inactivos).
class AdminDoctorsScreen extends ConsumerStatefulWidget {
  const AdminDoctorsScreen({super.key});

  @override
  ConsumerState<AdminDoctorsScreen> createState() => _AdminDoctorsScreenState();
}

class _AdminDoctorsScreenState extends ConsumerState<AdminDoctorsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final version = ref.watch(adminListsVersionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Médicos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.adminDoctorNew),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nuevo médico'),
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
              hint: 'Nombre o registro médico',
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          Expanded(
            child: PagedListView<AdminDoctor>(
              key: ValueKey((_query, version)),
              fetch: (page) => ref
                  .read(adminRepositoryProvider)
                  .doctors(query: _query, page: page),
              itemBuilder: (_, doctor) => _DoctorTile(doctor: doctor),
              // Espacio inferior para que el botón flotante no tape el último médico.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                96,
              ),
              empty: const MessageView(
                icon: Icons.medical_services_outlined,
                title: 'Sin médicos',
                message: 'No hay médicos que coincidan.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorTile extends StatelessWidget {
  const _DoctorTile({required this.doctor});

  final AdminDoctor doctor;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.adminDoctorEdit(doctor.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              InitialsAvatar(
                firstName: doctor.firstName,
                lastName: doctor.lastName,
                radius: 22,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dr(a). ${doctor.fullName}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      doctor.specialties.map((s) => s.name).join(' · '),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        doctor.active
                            ? const StatePill.active()
                            : const StatePill.inactive(),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'RM ${doctor.licenseNumber}',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===================================================================== formulario

/// Crear ([doctorId] nulo) o editar un médico.
class AdminDoctorFormScreen extends ConsumerWidget {
  const AdminDoctorFormScreen({super.key, this.doctorId});

  final int? doctorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final specialties = ref.watch(adminSpecialtiesProvider);
    final AsyncValue<AdminDoctor?> doctor = doctorId == null
        ? const AsyncData<AdminDoctor?>(null)
        : ref.watch(adminDoctorProvider(doctorId!));
    return Scaffold(
      appBar: AppBar(
        title: Text(doctorId == null ? 'Nuevo médico' : 'Editar médico'),
      ),
      body: AsyncValueView(
        value: specialties,
        onRetry: () => ref.invalidate(adminSpecialtiesProvider),
        data: (all) => AsyncValueView(
          value: doctor,
          onRetry: () => ref.invalidate(adminDoctorProvider(doctorId!)),
          data: (d) => _DoctorForm(doctor: d, specialties: all),
        ),
      ),
    );
  }
}

class _DoctorForm extends ConsumerStatefulWidget {
  const _DoctorForm({required this.doctor, required this.specialties});

  final AdminDoctor? doctor;
  final List<AdminSpecialty> specialties;

  @override
  ConsumerState<_DoctorForm> createState() => _DoctorFormState();
}

class _DoctorFormState extends ConsumerState<_DoctorForm> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController();
  late final _password = TextEditingController();
  late final _firstName = TextEditingController(text: widget.doctor?.firstName);
  late final _lastName = TextEditingController(text: widget.doctor?.lastName);
  late final _license = TextEditingController(
    text: widget.doctor?.licenseNumber,
  );
  late final _phone = TextEditingController(text: widget.doctor?.phone);
  late final _bio = TextEditingController(text: widget.doctor?.bio);
  late int _minutes = widget.doctor?.consultationMinutes ?? 30;
  late bool _active = widget.doctor?.active ?? true;
  late final Set<int> _specialtyIds = {
    ...?widget.doctor?.specialties.map((s) => s.id),
  };
  bool _saving = false;
  String? _specialtyError;

  bool get _creating => widget.doctor == null;

  @override
  void dispose() {
    for (final c in [
      _email,
      _password,
      _firstName,
      _lastName,
      _license,
      _phone,
      _bio,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final valid = _form.currentState!.validate();
    setState(
      () => _specialtyError = _specialtyIds.isEmpty
          ? 'Selecciona al menos una especialidad'
          : null,
    );
    if (!valid || _specialtyIds.isEmpty) return;

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(adminRepositoryProvider)
          .saveDoctor(
            DoctorForm(
              email: _email.text.trim(),
              password: _password.text,
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              licenseNumber: _license.text.trim(),
              phone: _phone.text.trim(),
              bio: _bio.text.trim(),
              consultationMinutes: _minutes,
              specialtyIds: _specialtyIds,
              active: _active,
            ),
            id: widget.doctor?.id,
          );
      invalidateAdmin(ref);
      messenger.showSnackBar(
        SnackBar(
          content: Text(_creating ? 'Médico creado.' : 'Cambios guardados.'),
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
    final selectable = widget.specialties
        .where((s) => s.active || _specialtyIds.contains(s.id))
        .toList();
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          if (_creating) ...[
            const _FormSection('Cuenta de acceso'),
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
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                'Compártela por un canal seguro; el médico podrá cambiarla.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          const _FormSection('Datos profesionales'),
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
          AppTextField(
            label: 'Registro médico',
            controller: _license,
            prefixIcon: Icons.badge_outlined,
            validator: (v) => RegExp(r'^[A-Za-z0-9-]{3,30}$').hasMatch(v ?? '')
                ? null
                : 'Registro inválido (3 a 30 letras, números o guiones)',
          ),
          const SizedBox(height: AppSpacing.md),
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
          TextFormField(
            controller: _bio,
            maxLines: 3,
            maxLength: 2000,
            decoration: const InputDecoration(
              labelText: 'Presentación (opcional)',
              alignLabelWithHint: true,
            ),
          ),
          DropdownButtonFormField<int>(
            initialValue: _minutes,
            decoration: const InputDecoration(
              labelText: 'Duración de la consulta',
              prefixIcon: Icon(Icons.timer_outlined),
            ),
            items: [
              for (final m in {15, 20, 30, 40, 45, 60, _minutes})
                DropdownMenuItem(value: m, child: Text('$m minutos')),
            ],
            onChanged: (m) => setState(() => _minutes = m ?? _minutes),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _FormSection('Especialidades'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in selectable)
                FilterChip(
                  label: Text(s.name),
                  selected: _specialtyIds.contains(s.id),
                  onSelected: (on) => setState(() {
                    on ? _specialtyIds.add(s.id) : _specialtyIds.remove(s.id);
                    _specialtyError = null;
                  }),
                ),
            ],
          ),
          if (_specialtyError != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                _specialtyError!,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ),
          if (!_creating) ...[
            const SizedBox(height: AppSpacing.lg),
            Card(
              margin: EdgeInsets.zero,
              child: SwitchListTile(
                value: _active,
                onChanged: (v) => setState(() => _active = v),
                title: const Text('Médico activo'),
                subtitle: const Text(
                  'Si lo desactivas deja de aparecer para reservar. '
                  'Su historial se conserva.',
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          PrimaryButton(
            label: _creating ? 'Crear médico' : 'Guardar cambios',
            icon: Icons.check_rounded,
            loading: _saving,
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: AppColors.primary),
      ),
    );
  }
}
