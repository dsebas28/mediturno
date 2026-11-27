import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../data/notifications_repository.dart';
import '../domain/notification_models.dart';

/// Preferencias de notificación: categorías y push. Cada cambio se guarda al instante.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  Future<void> _save(
    BuildContext context,
    WidgetRef ref,
    NotificationSettings updated,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(notificationsRepositoryProvider).updateSettings(updated);
      ref.invalidate(notificationSettingsProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Preferencias de notificación')),
      body: AsyncValueView(
        value: settings,
        onRetry: () => ref.invalidate(notificationSettingsProvider),
        data: (s) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screen),
          children: [
            if (!s.pushAvailable)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.primary),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Las notificaciones push no están activas en este servidor. '
                        'Las verás en el centro de notificaciones de la app.',
                      ),
                    ),
                  ],
                ),
              ),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.alarm_rounded),
                    title: const Text('Recordatorios de citas'),
                    subtitle: const Text('24 horas y 1 hora antes'),
                    value: s.appointmentReminders,
                    onChanged: (v) => _save(
                      context,
                      ref,
                      s.copyWith(appointmentReminders: v),
                    ),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.event_note_rounded),
                    title: const Text('Cambios en mis citas'),
                    subtitle: const Text(
                      'Reservas, confirmaciones, cancelaciones',
                    ),
                    value: s.appointmentUpdates,
                    onChanged: (v) =>
                        _save(context, ref, s.copyWith(appointmentUpdates: v)),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.campaign_rounded),
                    title: const Text('Avisos de MediTurno'),
                    value: s.adminMessages,
                    onChanged: (v) =>
                        _save(context, ref, s.copyWith(adminMessages: v)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.phone_android_rounded),
                title: const Text('Notificaciones push'),
                subtitle: const Text(
                  'Recibir avisos en el teléfono aunque la app esté cerrada',
                ),
                value: s.pushEnabled,
                onChanged: (v) =>
                    _save(context, ref, s.copyWith(pushEnabled: v)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
