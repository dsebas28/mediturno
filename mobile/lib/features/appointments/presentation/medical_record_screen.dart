import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../data/appointments_repository.dart';

/// Registro de atención (dato sensible: solo paciente titular y médico tratante; cada lectura se audita).
class MedicalRecordScreen extends ConsumerWidget {
  const MedicalRecordScreen({super.key, required this.appointmentId});

  final int appointmentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final record = ref.watch(medicalRecordProvider(appointmentId));
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de atención')),
      body: AsyncValueView(
        value: record,
        onRetry: () => ref.invalidate(medicalRecordProvider(appointmentId)),
        data: (r) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            Row(
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Información confidencial · Dr(a). ${r.doctorName}',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _Section('Motivo de consulta', r.chiefComplaint),
            _Section('Diagnóstico', r.diagnosis),
            _Section('Notas', r.notes),
            _Section('Fórmula e indicaciones', r.prescription),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.text);

  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null || text!.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(text!, style: const TextStyle(height: 1.45)),
          ],
        ),
      ),
    );
  }
}
