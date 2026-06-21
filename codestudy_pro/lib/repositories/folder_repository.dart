import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_helper.dart';
import '../models/folder.dart';

class FolderRepository {
  Future<List<Folder>> getAllFolders({String? type}) async {
    final db = await DatabaseHelper.database;
    final where = type != null ? 'WHERE type = ?' : '';
    final whereArgs = type != null ? [type] : [];
    final maps = await db.query(
      'folders',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );
    return maps.map((m) => Folder.fromMap(m)).toList();
  }

  Future<List<Folder>> getSubfolders(String parentId) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'folders',
      where: 'parentId = ?',
      whereArgs: [parentId],
      orderBy: 'name ASC',
    );
    return maps.map((m) => Folder.fromMap(m)).toList();
  }

  Future<Folder?> getFolderById(String id) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('folders', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Folder.fromMap(maps.first);
  }

  Future<void> insertFolder(Folder folder) async {
    final db = await DatabaseHelper.database;
    await db.insert('folders', folder.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateFolder(Folder folder) async {
    final db = await DatabaseHelper.database;
    await db.update('folders', folder.toMap(), where: 'id = ?', whereArgs: [folder.id]);
  }

  Future<void> deleteFolder(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getFolderCount() async {
    final db = await DatabaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM folders');
    return result.first['count'] as int;
  }
}

final folderRepositoryProvider = Provider<FolderRepository>((ref) {
  return FolderRepository();
});
