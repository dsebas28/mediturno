import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Preferencias NO sensibles de la app (nunca tokens ni datos personales).
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  bool get onboardingSeen =>
      _prefs.getBool(StorageKeys.onboardingSeen) ?? false;

  Future<void> markOnboardingSeen() =>
      _prefs.setBool(StorageKeys.onboardingSeen, true);
}

/// Instancia de SharedPreferences cargada en `main()` antes de arrancar la app.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider debe sobrescribirse en main() o en las pruebas.',
  ),
);

final appPreferencesProvider = Provider<AppPreferences>(
  (ref) => AppPreferences(ref.watch(sharedPreferencesProvider)),
);
