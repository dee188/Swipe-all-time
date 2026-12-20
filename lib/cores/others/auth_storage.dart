import 'package:shared_preferences/shared_preferences.dart';

class AuthStorage {
  SharedPreferences? sharedPreferences;

  Future<void> saveStringData(String key, String value) async {
    sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences?.setString(key, value);
  }

  Future<void> saveBoolData(String key, bool value) async {
    sharedPreferences = await SharedPreferences.getInstance();
    sharedPreferences?.setBool(key, value);
  }

  Future<String?>? getStringData(String key) async {
    sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences?.getString(key);
  }

  Future<bool> getBoolData(String key) async {
    sharedPreferences = await SharedPreferences.getInstance();
    return sharedPreferences?.getBool(key) ?? false;
  }
}
