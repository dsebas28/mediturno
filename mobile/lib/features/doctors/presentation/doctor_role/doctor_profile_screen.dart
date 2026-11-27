import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../profile/presentation/profile_menu.dart';
import '../../data/doctors_repository.dart';

class DoctorProfileScreen extends ConsumerWidget {
  const DoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(myDoctorProfileProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil profesional')),
      body: AsyncValueView(
        value: profile,
        onRetry: () => ref.invalidate(myDoctorProfileProvider),
        data: (p) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            ProfileHeader(
              firstName: p.firstName,
              lastName: p.lastName,
              subtitle: 'Registro médico ${p.licenseNumber}',
            ),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Información profesional',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              context.push(AppRoutes.doctorProfileEdit),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Editar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _Row('Correo', p.email),
                    _Row('Teléfono', p.phone ?? '—'),
                    _Row(
                      'Especialidades',
                      p.specialties.map((s) => s.name).join(', '),
                    ),
                    _Row(
                      'Duración de consulta',
                      '${p.consultationMinutes} min',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      p.bio?.isNotEmpty == true ? p.bio! : 'Sin presentación.',
                      style: const TextStyle(height: 1.4),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Nombre, registro y especialidades los gestiona el administrador.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const AccountMenu(
              sessionsRoute: AppRoutes.doctorSessions,
              notificationSettingsRoute: AppRoutes.doctorNotificationSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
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
    );
  }
}
