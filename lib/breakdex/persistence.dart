import 'package:shared_preferences/shared_preferences.dart';

import 'domain.dart';

const breakdexStorageKey = 'breakdex.app_state';

class BreakdexPersistence {
  const BreakdexPersistence(this._preferences);

  final SharedPreferences _preferences;

  static Future<BreakdexPersistence> open() async {
    final preferences = await SharedPreferences.getInstance();
    return BreakdexPersistence(preferences);
  }

  AppState? load() {
    final snapshot = _preferences.getString(breakdexStorageKey);
    if (snapshot == null) return null;
    return appStateFromEncoded(snapshot);
  }

  Future<void> save(AppState state) async {
    await _preferences.setString(breakdexStorageKey, encodeAppState(state));
  }
}
