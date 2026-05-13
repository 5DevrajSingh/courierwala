import 'package:shared_preferences/shared_preferences.dart';

class PrefService {
  static SharedPreferences? _prefs;



  /// Initialize once (App start me call karna hai)
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Set Data
  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  /// Get Data
  static String? getString(String key) {
    return _prefs?.getString(key);
  }

  static bool getBool(String key) {
    return _prefs?.getBool(key) ?? false;
  }

  /// Remove
  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }

  /// Clear
  static Future<void> clear() async {
    await _prefs?.clear();
  }
}