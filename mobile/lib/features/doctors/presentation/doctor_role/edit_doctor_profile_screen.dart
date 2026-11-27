import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../authentication/presentation/widgets/auth_scaffold.dart';
import '../../data/doctors_repository.dart';
import '../../domain/doctor_models.dart';

/// Duraciones de consulta ofrecidas en el formulario.
const consultationOptions = [10, 15, 20, 30, 40, 45, 60, 90, 120];

class EditDoctorProfileScreen extends ConsumerWidget {
  const EditDoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil profesional')),
      body: AsyncValueView(
        value: ref.watch(myDoctorProfileProvider),
        onRetry: () => ref.invalidate(myDoctorProfileProvider),
        data: (p) => _Form(profile: p),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.profile});

  final DoctorProfile profile;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _formKey = GlobalKey<FormState>();
  late final _bio = TextEditingController(text: widget.profile.bio);
  late final _phone = TextEditingController(text: widget.profile.phone);
  late int _minutes =
      consultationOptions.contains(widget.profile.consultationMinutes)
      ? widget.profile.consultationMinutes
      : 30;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _bio.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(doctorsRepositoryProvider)
          .updateMyProfile(
            bio: _bio.text.trim(),
            phone: _phone.text.trim(),
            consultationMinutes: _minutes,
          );
      ref.invalidate(myDoctorProfileProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Perfil actualizado.')));
      context.pop();
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          if (_error != null) FormErrorBanner(message: _error!),
          TextFormField(
            controller: _bio,
            maxLines: 6,
            maxLength: 2000,
            decoration: const InputDecoration(
              labelText: 'Presentación para tus pacientes',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            label: 'Teléfono de contacto',
            controller: _phone,
            keyboardType: TextInputType.phone,
            validator: Validators.optionalPhone,
          ),
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: _minutes,
            decoration: const InputDecoration(
              labelText: 'Duración de la consulta',
            ),
            items: [
              for (final m in consultationOptions)
                DropdownMenuItem(value: m, child: Text('$m minutos')),
            ],
            onChanged: (v) => setState(() => _minutes = v ?? _minutes),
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
