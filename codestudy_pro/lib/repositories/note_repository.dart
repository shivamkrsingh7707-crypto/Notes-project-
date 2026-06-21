import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_helper.dart';
import '../models/note.dart';

class NoteRepository {
  Future<List<Note>> getAllNotes({String? type}) async {
    final db = await DatabaseHelper.database;
    final where = type != null ? 'WHERE type = ?' : '';
    final whereArgs = type != null ? [type] : [];
    final maps = await db.query(
      'notes',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'updatedAt DESC',
    );
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  Future<List<Note>> getPinnedNotes() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'notes',
      where: 'isPinned = ?',
      whereArgs: [1],
      orderBy: 'updatedAt DESC',
    );
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  Future<List<Note>> getFavoriteNotes() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'notes',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'updatedAt DESC',
    );
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  Future<List<Note>> getRecentNotes({int limit = 10}) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'notes',
      orderBy: 'updatedAt DESC',
      limit: limit,
    );
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  Future<List<Note>> getNotesByFolder(String folderId) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'notes',
      where: 'folderId = ?',
      whereArgs: [folderId],
      orderBy: 'updatedAt DESC',
    );
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  Future<Note?> getNoteById(String id) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('notes', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Note.fromMap(maps.first);
  }

  Future<void> insertNote(Note note) async {
    final db = await DatabaseHelper.database;
    await db.insert('notes', note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateNote(Note note) async {
    final db = await DatabaseHelper.database;
    await db.update('notes', note.toMap(), where: 'id = ?', whereArgs: [note.id]);
  }

  Future<void> deleteNote(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> togglePin(String id, bool pinned) async {
    final db = await DatabaseHelper.database;
    await db.update('notes', {'isPinned': pinned ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleFavorite(String id, bool favorite) async {
    final db = await DatabaseHelper.database;
    await db.update('notes', {'isFavorite': favorite ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Note>> searchNotes(String query) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'notes',
      where: 'title LIKE ? OR content LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'updatedAt DESC',
    );
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  Future<int> getNoteCount() async {
    final db = await DatabaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM notes');
    return result.first['count'] as int;
  }
}

final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  return NoteRepository();
});
