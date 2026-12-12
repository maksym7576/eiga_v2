import 'dart:io';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class DatabaseService {
  /// Відкриває базу даних Isar для конкретного профілю у спільній папці 'eiga_v2' всередині системних документів
  static Future<Isar> openIsarDatabase({
    required String dbName,
    List<CollectionSchema<dynamic>> schemas = const [],
  }) async {
    final appDocDir = await getApplicationDocumentsDirectory();

    // Створюємо спільну підпапку 'eiga_v2' у папці документів
    final eigaDir = Directory(p.join(appDocDir.path, 'eiga_v2'));
    if (!await eigaDir.exists()) {
      await eigaDir.create(recursive: true);
    }

    if (Isar.getInstance(dbName) != null) {
      return Isar.getInstance(dbName)!;
    }

    return await Isar.open(
      schemas,
      directory: eigaDir.path,
      name: dbName,
    );
  }
}
