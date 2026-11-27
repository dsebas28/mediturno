import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../profile/presentation/profile_menu.dart';
import '../data/patients_repository.dart';
import '../domain/patient_profile.dart';

class PatientProfileScreen extends ConsumerWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myPatientProfileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: AsyncValueView(
        value: profile,
        onRetry: () => ref.invalidate(myPatientProfileProvider),
        data: (p) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            ProfileHeader(
              firstName: p.firstName,
              lastName: p.lastName,
              subtitle: p.email,
            ),
            const SizedBox(height: AppSpacing.xl),
            _PersonalData(profile: p),
            const SizedBox(height: AppSpacing.lg),
            const AccountMenu(
              sessionsRoute: AppRoutes.patientSessions,
              notificationSettingsRoute: AppRoutes.patientNotificationSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonalData extends StatelessWidget {
  const _PersonalData({required this.profile});

  final PatientProfile profile;

  @override
  Widget build(BuildContext context) {
    String orDash(String? v) => v == null || v.isEmpty ? '—' : v;
    final rows = <(String, String)>[
      ('Documento', '${profile.documentType.code} ${profile.documentNumber}'),
      (
        'Nacimiento',
        profile.birthDate == null
            ? '—'
            : Formatters.longDate(profile.birthDate!),
      ),
      ('Teléfono', orDash(profile.phone)),
      ('Género', profile.gender?.label ?? '—'),
      ('EPS', orDash(profile.eps)),
      ('Contacto de emergencia', orDash(profile.emergencyContactName)),
      ('Teléfono de emergencia', orDash(profile.emergencyContactPhone)),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Datos personales',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => context.push(AppRoutes.patientProfileEdit),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Editar'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        label,
                        style: const TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                    Expanded(flex: 3, child: Text(value)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
