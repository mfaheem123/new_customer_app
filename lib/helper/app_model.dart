import 'package:get_storage/get_storage.dart';

/// Thin wrapper over GetStorage so screens don't touch the box directly.
class AppModel {
  static final GetStorage _box = GetStorage();

  static Future<void> setString(String key, String value) => _box.write(key, value);
  static String? getString(String key) => _box.read<String>(key);
  static Future<void> setBool(String key, bool value) => _box.write(key, value);
  static bool getBool(String key, {bool defaultValue = false}) =>
      _box.read<bool>(key) ?? defaultValue;
  static Future<void> setInt(String key, int value) => _box.write(key, value);
  static int? getInt(String key) => _box.read<int>(key);
  static Future<void> clearKey(String key) => _box.remove(key);
  static Future<void> clearAll() => _box.erase();
}
