import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'core/storage/app_preferences.dart';
import 'features/notifications/push/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Intl.defaultLocale = AppConstants.locale;
  // Las tres inicializaciones son independientes: en paralelo, el primer cuadro llega antes.
  // Firebase solo si FIREBASE_ENABLED=true y la configuración existe; si no, la app sigue sin push.
  final (_, prefs, push) = await (
    initializeDateFormatting(AppConstants.locale),
    SharedPreferences.getInstance(),
    initPushService(),
  ).wait;

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        pushServiceProvider.overrideWithValue(push),
      ],
      child: const MediTurnoApp(),
    ),
  );
}
