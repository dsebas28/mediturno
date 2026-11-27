import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/initials_avatar.dart';
import '../../../../shared/widgets/state_views.dart';
import '../../data/appointments_repository.dart';

/// Pacientes con citas (no canceladas) con el médico autenticado.
class DoctorPatientsScreen extends ConsumerWidget {
  const DoctorPatientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patients = ref.watch(doctorPatientsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mis pacientes')),
      body: AsyncValueView(
        value: patients,
        onRetry: () => ref.invalidate(doctorPatientsProvider),
        data: (list) {
          if (list.isEmpty) {
            return const MessageView(
              icon: Icons.groups_rounded,
              title: 'Aún no tienes pacientes',
              message: 'Aquí aparecerán quienes reserven citas contigo.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(doctorPatientsProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screen),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) {
                final p = list[i];
                final last = p.lastAppointmentAt == null
                    ? '—'
                    : DateFormat.yMMMd('es_CO')
                          .format(p.lastAppointmentAt!.toLocal());
                return Card(
                  child: ListTile(
                    leading: InitialsAvatar(
                      firstName: p.firstName,
                      lastName: p.lastName,
                      radius: 22,
                    ),
                    title: Text(p.fullName),
                    subtitle: Text(
                      '${p.documentType?.code ?? ''} ${p.documentNumber ?? ''} · '
                      '${p.appointments} ${p.appointments == 1 ? 'cita' : 'citas'}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Última',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                        Text(last, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
