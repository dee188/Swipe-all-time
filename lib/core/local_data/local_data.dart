import 'dart:async';

import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:swipe/core/utils/config_reader.dart';
import 'package:swipe/cores/others/local_storage.dart';

import 'local_data_exporter.dart';

class LocalDataHandler {
  static late GetStorage appStorage;
  static List<String> excludedKeys = [
    LocalDataString.appThemeName,
  ];

  static Future<void> init() async {
    await GetStorage.init();
    appStorage = GetStorage();
    _initHive();
  }

  static Future<void> _initHive() async {
    final dir = await getApplicationDocumentsDirectory();
    Hive.init(dir.path);
    await Hive.openBox(ConfigReader.get<String>('hiveStorage') ?? 'app_hive');
  }

  static Future<void> storeData(
      {required String itemKey, required dynamic data}) async {
    if (appStorage.read(itemKey) != null) {
      await appStorage.remove(itemKey);
    }
    await appStorage.write(itemKey, data);
    _saveKey(itemKey: itemKey);
  }

  static dynamic fetchData({required String itemKey}) {
    // log.d(":::::::cache fetcher is called ::: key::$itemKey :::: data:: ${appStorage.read(itemKey)}");
    return appStorage.read(itemKey);
  }

  static Future<void> deleteData({required String itemKey}) async {
    // log.d(":::::::cache fetcher is called ::: key::$itemKey :::: data:: ${appStorage.read(itemKey)}");
    await appStorage.remove(itemKey);
    _saveKey(itemKey: itemKey, toRemove: true);
  }

  static void _saveKey({required String itemKey, bool toRemove = false}) {
    final savedKeys =
        fetchData(itemKey: LocalDataString.savedKeys) ?? <String>[];

    if (toRemove) {
      if (savedKeys.remove(itemKey)) {
        storeData(itemKey: LocalDataString.savedKeys, data: savedKeys);
      }
      return;
    }

    if (savedKeys.contains(itemKey)) return;

    savedKeys.add(itemKey);
    storeData(itemKey: LocalDataString.savedKeys, data: savedKeys);
  }

  static Future<void> eraseCache() async {
    final savedKeys =
        fetchData(itemKey: LocalDataString.savedKeys) ?? <String>[];
    await deleteData(itemKey: LocalDataString.appUserToken);
    if (HiveStorage.userId != null) {
      await deleteData(itemKey: HiveStorage.userId!);
    }
    // Iterate over a copy to avoid ConcurrentModificationError
    for (String key in savedKeys.toList()) {
      if (excludedKeys.contains(key)) continue;
      await deleteData(itemKey: key);
    }
  }
}
