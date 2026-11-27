import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/notifications/data/notifications_repository.dart';
import 'brand_logo.dart';

/// Destino de la barra de navegación inferior.
class ShellDestination {
  const ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.showsUnreadBadge = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Muestra el número de notificaciones sin leer.
  final bool showsUnreadBadge;
}

/// Ancho desde el que se usa el menú lateral (tablets en horizontal y computadores).
const double _railBreakpoint = 840;

/// Ancho desde el que el menú lateral muestra los nombres junto a los íconos.
const double _extendedBreakpoint = 1200;

/// Estructura de cada rol: contenido de la pestaña activa + navegación adaptable:
/// barra flotante inferior en celulares y menú lateral en tablets y computadores.
/// Cada pestaña conserva su propio historial ([StatefulNavigationShell]).
class RoleShell extends ConsumerWidget {
  const RoleShell({
    super.key,
    required this.navigationShell,
    required this.destinations,
  });

  final StatefulNavigationShell navigationShell;
  final List<ShellDestination> destinations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wantsBadge = destinations.any((d) => d.showsUnreadBadge);
    final unread = wantsBadge ? ref.watch(unreadCountProvider).value ?? 0 : 0;

    Widget icon(ShellDestination d, IconData data) =>
        d.showsUnreadBadge && unread > 0
        ? Badge(
            backgroundColor: AppColors.warning,
            label: Text(unread > 99 ? '99+' : '$unread'),
            child: Icon(data),
          )
        : Icon(data);

    void select(int index) => navigationShell.goBranch(
      index,
      // Tocar la pestaña activa vuelve a su pantalla inicial.
      initialLocation: index == navigationShell.currentIndex,
    );

    final width = MediaQuery.sizeOf(context).width;
    if (width >= _railBreakpoint) {
      return _SideMenuLayout(
        extended: width >= _extendedBreakpoint,
        selectedIndex: navigationShell.currentIndex,
        onSelected: select,
        destinations: [
          for (final d in destinations)
            NavigationRailDestination(
              icon: icon(d, d.icon),
              selectedIcon: icon(d, d.selectedIcon),
              label: Text(d.label),
            ),
        ],
        body: navigationShell,
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppColors.softShadow(0.12),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: select,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: icon(d, d.icon),
                    selectedIcon: icon(d, d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Menú lateral con la marca arriba y el contenido a la derecha (ancho máximo para lectura).
class _SideMenuLayout extends StatelessWidget {
  const _SideMenuLayout({
    required this.extended,
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
    required this.body,
  });

  final bool extended;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<NavigationRailDestination> destinations;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.white,
              boxShadow: AppColors.softShadow(0.06),
            ),
            child: SafeArea(
              right: false,
              child: NavigationRail(
                extended: extended,
                minExtendedWidth: 232,
                backgroundColor: AppColors.white,
                selectedIndex: selectedIndex,
                onDestinationSelected: onSelected,
                labelType: extended
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                indicatorColor: AppColors.primarySoft,
                indicatorShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                selectedIconTheme: const IconThemeData(
                  color: AppColors.primary,
                ),
                unselectedIconTheme: const IconThemeData(
                  color: AppColors.textMuted,
                ),
                selectedLabelTextStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelTextStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: extended
                      ? const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BrandEmblem(height: 30),
                            SizedBox(width: AppSpacing.sm),
                            BrandWordmark(fontSize: 20, showSwoosh: false),
                          ],
                        )
                      : const BrandEmblem(height: 30),
                ),
                destinations: destinations,
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
