import '../app/app_configs.dart';
import 'app_storage_service.dart';

class AppConfigService {
  final AppStorageService _storage;

  AppConfigService(this._storage);

  T get<T>(ConfigKey<T> config) {
    final value = _storage.get<T>(config.key);
    if (value != null) return value;
    return config.defaultValue;
  }

  Future<bool> set<T>(ConfigKey<T> config, T value) async {
    await _storage.set<T>(config.key, value);
    return true;
  }
}

extension AppConfigServiceShartcuts on AppConfigService {
  String get appLanguage => get(AppConfigs.appLanguage);
  set appLanguage(String value) => set(AppConfigs.appLanguage, value);

  bool get hasCompletedStartup => get(AppConfigs.hasCompletedStartup);
  set hasCompletedStartup(bool value) => set(AppConfigs.hasCompletedStartup, value);
}
