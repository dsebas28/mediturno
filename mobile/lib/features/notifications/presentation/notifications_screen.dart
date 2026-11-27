import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/state_views.dart';
import '../data/notifications_repository.dart';
import '../domain/notification_models.dart';

/// Centro de notificaciones. Al tocar una, se marca como leída y abre la cita relacionada.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({
    super.key,
    required this.appointmentRoute,
    required this.settingsRoute,
  });

  /// Ruta del detalle de cita según el rol (paciente o médico).
  final String Function(int appointmentId) appointmentRoute;
  final String settingsRoute;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    AppNotification n,
  ) async {
    if (!n.read) {
      try {
        await ref.read(notificationsRepositoryProvider).markRead(n.id);
      } catch (_) {
        // Si falla, la notificación sigue como no leída; no bloquea la navegación.
      }
      ref
        ..invalidate(notificationsProvider)
        ..invalidate(unreadCountProvider);
    }
    if (n.appointmentId != null && context.mounted) {
      await context.push(appointmentRoute(n.appointmentId!));
    }
  }

  Future<void> _markAll(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(notificationsRepositoryProvider).markAllRead();
      ref
        ..invalidate(notificationsProvider)
        ..invalidate(unreadCountProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final hasUnread = items.value?.any((n) => !n.read) ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          if (hasUnread)
            IconButton(
              tooltip: 'Marcar todas como leídas',
              icon: const Icon(Icons.done_all_rounded),
              onPressed: () => _markAll(context, ref),
            ),
          IconButton(
            tooltip: 'Preferencias',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => context.push(settingsRoute),
          ),
        ],
      ),
      body: AsyncValueView(
        value: items,
        onRetry: () => ref.invalidate(notificationsProvider),
        data: (list) {
          if (list.isEmpty) {
            return const MessageView(
              icon: Icons.notifications_none_rounded,
              title: 'No tienes notificaciones',
              message: 'Aquí verás confirmaciones, cambios y recordatorios de tus citas.',
            );
          }
          return RefreshIndicator(
            onRefresh: () {
              ref.invalidate(unreadCountProvider);
              return ref.refresh(notificationsProvider.future);
            },
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              itemCount: list.length,
              separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
              itemBuilder: (context, i) => _NotificationTile(
                notification: list[i],
                onTap: () => _open(context, ref, list[i]),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  static (IconData, Color) _style(NotificationKind kind) => switch (kind) {
    NotificationKind.created => (Icons.event_note_rounded, AppColors.primary),
    NotificationKind.confirmed => (
      Icons.check_circle_rounded,
      AppColors.success,
    ),
    NotificationKind.cancelled => (Icons.event_busy_rounded, AppColors.error),
    NotificationKind.rescheduled => (
      Icons.edit_calendar_rounded,
      AppColors.warning,
    ),
    NotificationKind.reminder => (Icons.alarm_rounded, AppColors.teal),
    NotificationKind.admin => (Icons.campaign_rounded, AppColors.primaryDark),
  };

  static String _ago(DateTime at) {
    final diff = DateTime.now().difference(at.toLocal());
    if (diff.inMinutes < 1) return 'Ahora';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} d';
    return DateFormat.yMMMd('es_CO').format(at.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final (icon, color) = _style(n.type);
    return Material(
      color: n.read
          ? Colors.transparent
          : AppColors.primarySoft.withValues(alpha: 0.5),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screen,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: TextStyle(
                              fontWeight: n.read
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          _ago(n.createdAt),
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      n.body,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              if (!n.read)
                Container(
                  margin: const EdgeInsets.only(left: AppSpacing.sm, top: 6),
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
