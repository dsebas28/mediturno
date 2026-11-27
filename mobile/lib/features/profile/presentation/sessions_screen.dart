import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/sessions_repository.dart';
import '../domain/active_session.dart';

/// Dispositivos con sesión abierta. Cerrar una sesión revoca su refresh token en el servidor.
class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    ActiveSession session,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(sessionsRepositoryProvider).revoke(session.id);
      ref.invalidate(activeSessionsProvider);
      messenger.showSnackBar(const SnackBar(content: Text('Sesión cerrada.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(activeSessionsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Sesiones activas')),
      body: AsyncValueView(
        value: sessions,
        onRetry: () => ref.invalidate(activeSessionsProvider),
        data: (items) {
          if (items.isEmpty) {
            return const MessageView(
              icon: Icons.devices_rounded,
              title: 'No hay sesiones activas',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screen),
            children: [
              const Text(
                'Si no reconoces un dispositivo, cierra su sesión y cambia tu contraseña.',
                style: TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Column(
                  children: [
                    for (final (i, s) in items.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.smartphone_rounded,
                          color: AppColors.primary,
                        ),
                        title: Text(s.device ?? 'Dispositivo desconocido'),
                        subtitle: Text(
                          'Última actividad: ${Formatters.dateTime(s.lastActivityAt)}'
                          '${s.ipAddress == null ? '' : '\nIP ${s.ipAddress}'}',
                        ),
                        isThreeLine: s.ipAddress != null,
                        trailing: TextButton(
                          onPressed: () => _revoke(context, ref, s),
                          child: const Text('Cerrar'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
