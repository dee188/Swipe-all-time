import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class MyCacheManager extends CacheManager {
  static const key = "swipeLocalStorage";

  static final MyCacheManager _instance = MyCacheManager._();

  factory MyCacheManager() {
    return _instance;
  }

  MyCacheManager._()
      : super(
          Config(
            key,
            stalePeriod: Duration(hours: 72),
            maxNrOfCacheObjects: 200,
          ),
        );
}

final cacheManagerProvider = Provider<MyCacheManager>(
  (ref) {
    return MyCacheManager();
  },
);
