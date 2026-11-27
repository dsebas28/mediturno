import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/notifications/push/push_coordinator.dart';

/// Widget raíz de MediTurno.
class MediTurnoApp extends ConsumerWidget {
  const MediTurnoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mantiene vivo el coordinador de push (registro del dispositivo y apertura de avisos).
    ref.watch(pushCoordinatorProvider);
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('es', 'CO'),
      supportedLocales: const [Locale('es', 'CO'), Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      scaffoldMessengerKey: rootMessengerKey,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
