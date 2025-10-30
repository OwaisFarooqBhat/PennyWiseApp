import 'package:shared_preferences/shared_preferences.dart';

class WebStorageService {
  static SharedPreferences? _prefs;
  
  static Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
  
  static Future<void> setString(String key, String value) async {
    await initialize();
    await _prefs!.setString(key, value);
  }
  
  static Future<String?> getString(String key) async {
    await initialize();
    return _prefs!.getString(key);
  }
  
  static Future<void> remove(String key) async {
    await initialize();
    await _prefs!.remove(key);
  }
  
  static Future<Set<String>> getKeys() async {
    await initialize();
    return _prefs!.getKeys();
  }
  
  static Future<void> clear() async {
    await initialize();
    await _prefs!.clear();
  }
}