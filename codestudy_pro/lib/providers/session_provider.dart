import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/session.dart';
import '../../repositories/session_repository.dart';

final studySessionsProvider = FutureProvider<List<StudySession>>((ref) async {
  final repository = ref.watch(sessionRepositoryProvider);
  return repository.getStudySessions();
});

final totalStudyMinutesProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(sessionRepositoryProvider);
  return repository.getTotalStudyMinutes();
});

final todayStudyMinutesProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(sessionRepositoryProvider);
  return repository.getTodayStudyMinutes();
});

final codingProjectsProvider = StateNotifierProvider<CodingProjectNotifier, AsyncValue<List<CodingProject>>>((ref) {
  final repository = ref.watch(sessionRepositoryProvider);
  return CodingProjectNotifier(repository);
});

class CodingProjectNotifier extends StateNotifier<AsyncValue<List<CodingProject>>> {
  final SessionRepository _repository;

  CodingProjectNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadProjects();
  }

  Future<void> loadProjects() async {
    state = const AsyncValue.loading();
    try {
      final projects = await _repository.getCodingProjects();
      state = AsyncValue.data(projects);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addProject(CodingProject project) async {
    await _repository.insertCodingProject(project);
    await loadProjects();
  }

  Future<void> updateProject(CodingProject project) async {
    await _repository.updateCodingProject(project);
    await loadProjects();
  }

  Future<void> deleteProject(String id) async {
    await _repository.deleteCodingProject(id);
    await loadProjects();
  }
}

final pomodoroSessionsProvider = FutureProvider<List<PomodoroSession>>((ref) async {
  final repository = ref.watch(sessionRepositoryProvider);
  return repository.getPomodoroSessions();
});

final totalPomodorosProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(sessionRepositoryProvider);
  return repository.getTotalPomodoros();
});
