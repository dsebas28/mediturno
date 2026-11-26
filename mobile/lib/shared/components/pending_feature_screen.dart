import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../widgets/state_views.dart';

/// Pantalla provisional para secciones cuya funcionalidad se implementa en una fase posterior.
///
/// Deja explícito que la función aún NO existe (no se simulan datos).
class PendingFeatureScreen extends StatelessWidget {
  const PendingFeatureScreen({
    super.key,
    required this.title,
    required this.phase,
    this.icon = Icons.construction_rounded,
    this.action,
    this.showAppBar = true,
  });

  final String title;

  /// Fase del plan en la que se implementa.
  final int phase;
  final IconData icon;
  final Widget? action;
  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar ? AppBar(title: Text(title)) : null,
      body: MessageView(
        icon: icon,
        iconColor: AppColors.teal,
        title: '$title: en construcción',
        message: 'Esta sección se implementa en la Fase $phase del proyecto.',
        action: action,
      ),
    );
  }
}
