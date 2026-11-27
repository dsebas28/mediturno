import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../authentication/presentation/widgets/auth_scaffold.dart';
import '../../data/appointments_repository.dart';
import '../../domain/appointment_models.dart';

/// Registro de la atención por parte del médico (historia clínica opcional).
class CompleteAppointmentScreen extends ConsumerStatefulWidget {
  const CompleteAppointmentScreen({super.key, required this.appointmentId});

  final int appointmentId;

  @override
  ConsumerState<CompleteAppointmentScreen> createState() =>
      _CompleteAppointmentScreenState();
}

class _CompleteAppointmentScreenState
    extends ConsumerState<CompleteAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _complaint = TextEditingController();
  final _diagnosis = TextEditingController();
  final _notes = TextEditingController();
  final _prescription = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_complaint, _diagnosis, _notes, _prescription]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _hasClinicalData => [
    _complaint,
    _diagnosis,
    _notes,
    _prescription,
  ].any((c) => c.text.trim().isNotEmpty);

  String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(appointmentsRepositoryProvider)
          .complete(
            widget.appointmentId,
            CompleteAppointment(
              chiefComplaint: _text(_complaint),
              diagnosis: _text(_diagnosis),
              notes: _text(_notes),
              prescription: _text(_prescription),
            ),
          );
      invalidateAppointments(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Atención registrada.')));
      context.pop();
    } on AppException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    String label,
    TextEditingController c,
    int max, {
    int lines = 3,
    FormFieldValidator<String>? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: TextFormField(
      controller: c,
      maxLines: lines,
      maxLength: max,
      validator: validator,
      decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar atención')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            if (_error != null) FormErrorBanner(message: _error!),
            const Text(
              'Los datos clínicos son opcionales. Solo los verán el paciente y tú.',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.lg),
            _field('Motivo de consulta', _complaint, 1000),
            _field(
              'Diagnóstico',
              _diagnosis,
              2000,
              validator: (v) =>
                  _hasClinicalData && (v == null || v.trim().isEmpty)
                  ? 'El diagnóstico es obligatorio si registras datos clínicos'
                  : null,
            ),
            _field('Notas', _notes, 4000, lines: 4),
            _field('Fórmula e indicaciones', _prescription, 4000, lines: 4),
            PrimaryButton(
              label: 'Marcar como atendida',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
