import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsService {
  static const String _keyOnboardingDone = 'onboarding_done';
  static const String _keyPermissionsDone = 'permissions_done';
  static const String _keyUserId = 'user_id';

  final SharedPreferences _prefs;

  SharedPrefsService(this._prefs);

  bool get isOnboardingDone => _prefs.getBool(_keyOnboardingDone) ?? false;
  Future<void> setOnboardingDone() => _prefs.setBool(_keyOnboardingDone, true);

  bool get isPermissionsDone => _prefs.getBool(_keyPermissionsDone) ?? false;
  Future<void> setPermissionsDone() =>
      _prefs.setBool(_keyPermissionsDone, true);

  String? get userId => _prefs.getString(_keyUserId);
  Future<void> setUserId(String id) => _prefs.setString(_keyUserId, id);
  Future<void> clearUserId() => _prefs.remove(_keyUserId);
}
