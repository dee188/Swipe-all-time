import 'package:equatable/equatable.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/logger_service.dart';

final remoteConfigServiceProvider = Provider(
  (ref) => RemoteConfigService(remoteConfig: FirebaseRemoteConfig.instance)
    ..initialize(),
);

class RemoteConfigService {
  final FirebaseRemoteConfig remoteConfig;
  RemoteConfigService({required this.remoteConfig});

  final defaults = const ConfigDataModel().toMap();

  Future<void> initialize() async {
    try {
      await remoteConfig.ensureInitialized();
      await remoteConfig.setDefaults(defaults);
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: Duration.zero,
        ),
      );
      await remoteConfig.fetchAndActivate();
      log.d('Remote Config initialized');
    } catch (e, stacktrace) {
      log.d("Remote Config initialization failed: $e, Stacktrace: $stacktrace");
    }
  }

  void activate() async {
    final isChanged = await remoteConfig.fetchAndActivate();
    log.d(isChanged ? 'Remote Config activated' : 'Remote Config not changed');
  }

  ConfigDataModel getConfig() {
    try {
      final Map<String, dynamic> configMap = {};
      for (final key in defaults.keys) {
        configMap[key] = remoteConfig.getString(key);
      }

      final configData = ConfigDataModel.fromMap(configMap);
      log.d("✅ Remote Config fetched: $configData");
      return configData;
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: '❌ Error in fetching config data',
      );
      return const ConfigDataModel();
    }
  }

  Stream<RemoteConfigUpdate> onChanged() {
    log.d('Remote config listener initialized');
    return remoteConfig.onConfigUpdated;
  }
}

class ConfigDataModel extends Equatable {
  // Social Auth Configuration
  final bool enableGoogleAuth;
  final bool enableAppleAuth;

  const ConfigDataModel({
    this.enableGoogleAuth = true,
    this.enableAppleAuth = true,
  });

  @override
  List<Object?> get props => [
        enableGoogleAuth,
        enableAppleAuth,
      ];

  Map<String, dynamic> toMap() => {
        'ENABLE_GOOGLE_AUTH': enableGoogleAuth.toString(),
        'ENABLE_APPLE_AUTH': enableAppleAuth.toString(),
      };

  factory ConfigDataModel.fromMap(Map<String, dynamic> map) => ConfigDataModel(
        enableGoogleAuth: map['ENABLE_GOOGLE_AUTH']?.toLowerCase() != 'false',
        enableAppleAuth: map['ENABLE_APPLE_AUTH']?.toLowerCase() != 'false',
      );
}
