import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_helper.dart';
import '../models/task.dart';

class TaskRepository {
  Future<List<Task>> getAllTasks() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('tasks', orderBy: 'createdAt DESC');
    return maps.map((m) => Task.fromMap(m)).toList();
  }

  Future<List<Task>> getTodayTasks() async {
    final db = await DatabaseHelper.database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final maps = await db.query(
      'tasks',
      where: 'dueDate >= ? AND dueDate < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => Task.fromMap(m)).toList();
  }

  Future<List<Task>> getIncompleteTasks() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'tasks',
      where: 'isCompleted = ?',
      whereArgs: [0],
      orderBy: 'createdAt DESC',
    );
    return maps.map((m) => Task.fromMap(m)).toList();
  }

  Future<Task?> getTaskById(String id) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Task.fromMap(maps.first);
  }

  Future<void> insertTask(Task task) async {
    final db = await DatabaseHelper.database;
    await db.insert('tasks', task.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateTask(Task task) async {
    final db = await DatabaseHelper.database;
    await db.update('tasks', task.toMap(), where: 'id = ?', whereArgs: [task.id]);
  }

  Future<void> deleteTask(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleComplete(String id, bool completed) async {
    final db = await DatabaseHelper.database;
    await db.update('tasks', {'isCompleted': completed ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getTaskCount() async {
    final db = await DatabaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM tasks');
    return result.first['count'] as int;
  }

  Future<int> getCompletedTaskCount() async {
    final db = await DatabaseHelper.database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM tasks WHERE isCompleted = 1');
    return result.first['count'] as int;
  }
}

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository();
});
