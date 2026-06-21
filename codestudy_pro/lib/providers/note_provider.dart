import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/note.dart';
import '../../repositories/note_repository.dart';

class NoteNotifier extends StateNotifier<AsyncValue<List<Note>>> {
  final NoteRepository _repository;

  NoteNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadNotes();
  }

  Future<void> loadNotes({String? type}) async {
    state = const AsyncValue.loading();
    try {
      final notes = await _repository.getAllNotes(type: type);
      state = AsyncValue.data(notes);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addNote(Note note) async {
    await _repository.insertNote(note);
    await loadNotes();
  }

  Future<void> updateNote(Note note) async {
    await _repository.updateNote(note);
    await loadNotes();
  }

  Future<void> deleteNote(String id) async {
    await _repository.deleteNote(id);
    await loadNotes();
  }

  Future<void> togglePin(String id) async {
    final notes = state.value ?? [];
    final note = notes.firstWhere((n) => n.id == id);
    await _repository.togglePin(id, !note.isPinned);
    await loadNotes();
  }

  Future<void> toggleFavorite(String id) async {
    final notes = state.value ?? [];
    final note = notes.firstWhere((n) => n.id == id);
    await _repository.toggleFavorite(id, !note.isFavorite);
    await loadNotes();
  }
}

final noteProvider = StateNotifierProvider<NoteNotifier, AsyncValue<List<Note>>>((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return NoteNotifier(repository);
});

// Pinned notes provider
final pinnedNotesProvider = FutureProvider<List<Note>>((ref) async {
  final repository = ref.watch(noteRepositoryProvider);
  return repository.getPinnedNotes();
});

// Favorite notes provider
final favoriteNotesProvider = FutureProvider<List<Note>>((ref) async {
  final repository = ref.watch(noteRepositoryProvider);
  return repository.getFavoriteNotes();
});

// Recent notes provider
final recentNotesProvider = FutureProvider<List<Note>>((ref) async {
  final repository = ref.watch(noteRepositoryProvider);
  return repository.getRecentNotes();
});

// Notes by folder provider
final notesByFolderProvider = FutureProvider.family<List<Note>, String>((ref, folderId) async {
  final repository = ref.watch(noteRepositoryProvider);
  return repository.getNotesByFolder(folderId);
});

// Search provider
final searchProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<Note>>((ref) async {
  final query = ref.watch(searchProvider);
  if (query.isEmpty) return [];
  final repository = ref.watch(noteRepositoryProvider);
  return repository.searchNotes(query);
});
