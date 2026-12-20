import 'dart:convert';

import 'package:flutter/services.dart';

class ConfigReader {
  static Map<String, dynamic>? _config;

  /// Loads JSON config from config/app_config.json
  static Future<void> initialize() async {
    if (_config != null) return; // already loaded

    final configString = await rootBundle.loadString('config/app_config.json');

    _config = json.decode(configString) as Map<String, dynamic>;
  }

  /// Safely retrieve value from JSON
  static T? get<T>(String key) {
    if (_config == null) {
      throw Exception(
          "ConfigReader not initialized. Call initialize() in main()");
    }
    return _config![key] as T?;
  }

  /// Force a key to exist
  static T require<T>(String key) {
    final value = get<T>(key);
    if (value == null) {
      throw Exception("Config key '$key' missing in config/app_config.json");
    }
    return value;
  }
}
