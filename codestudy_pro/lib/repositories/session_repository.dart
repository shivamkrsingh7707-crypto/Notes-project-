import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database_helper.dart';
import '../models/session.dart';

class SessionRepository {
  Future<List<StudySession>> getStudySessions() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('study_sessions', orderBy: 'date DESC');
    return maps.map((m) => StudySession.fromMap(m)).toList();
  }

  Future<void> insertStudySession(StudySession session) async {
    final db = await DatabaseHelper.database;
    await db.insert('study_sessions', session.toMap());
  }

  Future<int> getTotalStudyMinutes() async {
    final db = await DatabaseHelper.database;
    final result = await db.rawQuery('SELECT COALESCE(SUM(duration), 0) as total FROM study_sessions');
    return result.first['total'] as int;
  }

  Future<int> getTodayStudyMinutes() async {
    final db = await DatabaseHelper.database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(duration), 0) as total FROM study_sessions WHERE date >= ?',
      [startOfDay.toIso8601String()],
    );
    return result.first['total'] as int;
  }

  Future<List<CodingProject>> getCodingProjects() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('coding_projects', orderBy: 'updatedAt DESC');
    return maps.map((m) => CodingProject.fromMap(m)).toList();
  }

  Future<void> insertCodingProject(CodingProject project) async {
    final db = await DatabaseHelper.database;
    await db.insert('coding_projects', project.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateCodingProject(CodingProject project) async {
    final db = await DatabaseHelper.database;
    await db.update('coding_projects', project.toMap(), where: 'id = ?', whereArgs: [project.id]);
  }

  Future<void> deleteCodingProject(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete('coding_projects', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<PomodoroSession>> getPomodoroSessions() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('pomodoro_sessions', orderBy: 'date DESC');
    return maps.map((m) => PomodoroSession.fromMap(m)).toList();
  }

  Future<void> insertPomodoroSession(PomodoroSession session) async {
    final db = await DatabaseHelper.database;
    await db.insert('pomodoro_sessions', session.toMap());
  }

  Future<int> getTotalPomodoros() async {
    final db = await DatabaseHelper.database;
    final result = await db.rawQuery('SELECT COALESCE(SUM(completedPomodoros), 0) as total FROM pomodoro_sessions');
    return result.first['total'] as int;
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository();
});
