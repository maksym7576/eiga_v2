import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class AppStorageService {
  AppStorageService(this._data);

  final Map<String, dynamic> _data;

  static Future<Directory> getEigaDirectory() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final eigaDir = Directory(p.join(appDocDir.path, 'eiga_v2'));
    if (!await eigaDir.exists()) {
      await eigaDir.create(recursive: true);
    }
    return eigaDir;
  }

  static Future<AppStorageService> init() async {
    try {
      final dir = await getEigaDirectory();
      final file = File(p.join(dir.path, 'settings.json'));
      if (await file.exists()) {
        final content = await file.readAsString();
        if (content.isNotEmpty) {
          final map = jsonDecode(content) as Map<String, dynamic>;
          return AppStorageService(map);
        }
      }
    } catch (_) {}
    return AppStorageService({});
  }

  Future<void> _persist() async {
    try {
      final dir = await getEigaDirectory();
      final file = File(p.join(dir.path, 'settings.json'));
      await file.writeAsString(jsonEncode(_data));
    } catch (_) {}
  }

  T? get<T>(String key) {
    final val = _data[key];
    if (val is T) return val;
    return null;
  }

  Future<void> set<T>(String key, T value) async {
    _data[key] = value;
    await _persist();
  }

  String? getString(String key) => get<String>(key);
  Future<void> setString(String key, String value) => set<String>(key, value);

  bool? getBool(String key) => get<bool>(key);
  Future<void> setBool(String key, bool value) => set<bool>(key, value);

  List<String>? getStringList(String key) {
    final val = _data[key];
    if (val is List) {
      return val.map((e) => e.toString()).toList();
    }
    return null;
  }

  Future<void> setStringList(String key, List<String> value) => set<List<String>>(key, value);
}
