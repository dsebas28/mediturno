import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../authentication/domain/session.dart';
import '../../authentication/presentation/session_controller.dart';
import '../../profile/presentation/profile_menu.dart';

/// Perfil del administrador: identidad de la sesión y opciones de cuenta.
class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final email = session is SessionAuthenticated ? session.user.email : '';
    return Scaffold(
      appBar: AppBar(title: const Text('Mi cuenta')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          ProfileHeader(
            firstName: 'Administrador',
            lastName: '',
            subtitle: email,
          ),
          const SizedBox(height: AppSpacing.xl),
          const AccountMenu(
            sessionsRoute: AppRoutes.adminSessions,
            notificationSettingsRoute: AppRoutes.adminNotificationSettings,
          ),
        ],
      ),
    );
  }
}
