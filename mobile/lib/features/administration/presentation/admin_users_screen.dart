import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_call.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/paged_list_view.dart';
import '../../../shared/widgets/state_views.dart';
import '../../authentication/domain/session.dart';
import '../../authentication/presentation/session_controller.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';
import 'widgets/admin_widgets.dart';

/// Cuentas de usuario: búsqueda por correo, filtro por rol y acciones administrativas.
class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  String _query = '';
  AdminRole? _role;

  @override
  Widget build(BuildContext context) {
    final version = ref.watch(adminListsVersionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Usuarios')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.sm,
            ),
            child: Column(
              children: [
                AdminSearchField(
                  hint: 'Buscar por correo',
                  onChanged: (q) => setState(() => _query = q),
                ),
                const SizedBox(height: AppSpacing.sm),
                FilterChipsRow<AdminRole>(
                  options: AdminRole.values,
                  selected: _role,
                  labelOf: (r) => r.label,
                  onSelected: (r) => setState(() => _role = r),
                ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<AdminUser>(
              key: ValueKey((_query, _role, version)),
              fetch: (page) => ref
                  .read(adminRepositoryProvider)
                  .users(query: _query, role: _role, page: page),
              itemBuilder: (_, user) => _UserCard(user: user),
              empty: const MessageView(
                icon: Icons.person_search_rounded,
                title: 'Sin resultados',
                message: 'Prueba con otro correo o rol.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.user});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final roles = user.roleSet;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          // Sobre el navegador raíz para cubrir también la barra de navegación flotante.
          useRootNavigator: true,
          builder: (_) => _UserActionsSheet(user: user),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _roleColor(roles).withValues(alpha: 0.12),
                child: Icon(_roleIcon(roles), color: _roleColor(roles)),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (user.displayName != null)
                      Text(
                        user.email,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final r in roles)
                          StatePill(label: r.label, color: AppColors.primary),
                        if (!user.enabled) const StatePill.inactive(),
                        if (user.temporarilyLocked)
                          const StatePill(
                            label: 'Bloqueado',
                            color: AppColors.warning,
                            icon: Icons.lock_clock_rounded,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.more_vert_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _roleIcon(Set<AdminRole> roles) =>
      roles.contains(AdminRole.admin)
      ? Icons.admin_panel_settings_rounded
      : roles.contains(AdminRole.doctor)
      ? Icons.medical_services_rounded
      : Icons.person_rounded;

  static Color _roleColor(Set<AdminRole> roles) =>
      roles.contains(AdminRole.admin)
      ? AppColors.navy
      : roles.contains(AdminRole.doctor)
      ? AppColors.brandBlue
      : AppColors.teal;
}

class _UserActionsSheet extends ConsumerStatefulWidget {
  const _UserActionsSheet({required this.user});

  final AdminUser user;

  @override
  ConsumerState<_UserActionsSheet> createState() => _UserActionsSheetState();
}

class _UserActionsSheetState extends ConsumerState<_UserActionsSheet> {
  late Set<AdminRole> _roles = widget.user.roleSet;
  bool _busy = false;

  AdminUser get u => widget.user;

  bool get _isMe {
    final session = ref.read(sessionControllerProvider);
    return session is SessionAuthenticated && session.user.id == u.id;
  }

  Future<void> _run(Future<AdminUser> Function() action, String done) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await action();
      invalidateAdmin(ref);
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(adminRepositoryProvider);
    final rolesChanged =
        _roles.length != u.roleSet.length || !_roles.containsAll(u.roleSet);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(u.title, style: Theme.of(context).textTheme.titleLarge),
            Text(u.email, style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              u.lastLoginAt == null
                  ? 'Nunca ha iniciado sesión'
                  : 'Último ingreso: ${Formatters.dateTime(u.lastLoginAt!.toLocal())}',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Roles', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final r in AdminRole.values)
                  FilterChip(
                    label: Text(r.label),
                    selected: _roles.contains(r),
                    onSelected: _busy
                        ? null
                        : (on) => setState(() {
                            _roles = {..._roles};
                            on ? _roles.add(r) : _roles.remove(r);
                          }),
                  ),
              ],
            ),
            const Text(
              'Paciente y médico requieren su perfil. Al cambiar roles se '
              'cierran las sesiones del usuario.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_busy)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (rolesChanged)
                FilledButton.icon(
                  onPressed: _roles.isEmpty
                      ? null
                      : () => _run(
                          () => repo.setUserRoles(u.id, _roles),
                          'Roles actualizados.',
                        ),
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Guardar roles'),
                ),
              if (u.temporarilyLocked) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () =>
                      _run(() => repo.unlockUser(u.id), 'Cuenta desbloqueada.'),
                  icon: const Icon(Icons.lock_open_rounded),
                  label: const Text('Desbloquear'),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              if (!_isMe)
                OutlinedButton.icon(
                  style: u.enabled
                      ? OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                        )
                      : null,
                  onPressed: () => _run(
                    () => repo.setUserEnabled(u.id, enabled: !u.enabled),
                    u.enabled ? 'Cuenta desactivada.' : 'Cuenta activada.',
                  ),
                  icon: Icon(
                    u.enabled
                        ? Icons.person_off_rounded
                        : Icons.person_add_alt_1_rounded,
                  ),
                  label: Text(
                    u.enabled ? 'Desactivar cuenta' : 'Activar cuenta',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
