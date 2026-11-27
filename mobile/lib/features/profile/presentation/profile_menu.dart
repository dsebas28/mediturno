import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../authentication/presentation/auth_controller.dart';

/// Cabecera de perfil reutilizada por paciente, médico y administrador.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.subtitle,
  });

  final String firstName;
  final String lastName;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InitialsAvatar(firstName: firstName, lastName: lastName, radius: 40),
        const SizedBox(height: AppSpacing.md),
        Text(
          '$firstName $lastName'.trim(),
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textMuted),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class ProfileMenuTile extends StatelessWidget {
  const ProfileMenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.primary),
      title: Text(label, style: TextStyle(color: color)),
      trailing: color == null
          ? const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted)
          : null,
      onTap: onTap,
    );
  }
}

/// Opciones comunes de cuenta: sesiones, política de datos y cierre de sesión.
class AccountMenu extends ConsumerWidget {
  const AccountMenu({
    super.key,
    required this.sessionsRoute,
    required this.notificationSettingsRoute,
  });

  final String sessionsRoute;
  final String notificationSettingsRoute;

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text('¿Quieres cerrar tu sesión en este dispositivo?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authControllerProvider).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Column(
        children: [
          ProfileMenuTile(
            icon: Icons.notifications_active_outlined,
            label: 'Notificaciones',
            onTap: () => context.push(notificationSettingsRoute),
          ),
          const Divider(height: 1),
          ProfileMenuTile(
            icon: Icons.devices_rounded,
            label: 'Sesiones activas',
            onTap: () => context.push(sessionsRoute),
          ),
          const Divider(height: 1),
          ProfileMenuTile(
            icon: Icons.privacy_tip_outlined,
            label: 'Tratamiento de datos personales',
            onTap: () => context.push(AppRoutes.privacyPolicy),
          ),
          const Divider(height: 1),
          ProfileMenuTile(
            icon: Icons.logout_rounded,
            label: 'Cerrar sesión',
            color: AppColors.error,
            onTap: () => _confirmLogout(context, ref),
          ),
        ],
      ),
    );
  }
}
