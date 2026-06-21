import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/folder.dart';
import '../../repositories/folder_repository.dart';

class FolderNotifier extends StateNotifier<AsyncValue<List<Folder>>> {
  final FolderRepository _repository;

  FolderNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadFolders();
  }

  Future<void> loadFolders({String? type}) async {
    state = const AsyncValue.loading();
    try {
      final folders = await _repository.getAllFolders(type: type);
      state = AsyncValue.data(folders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addFolder(Folder folder) async {
    await _repository.insertFolder(folder);
    await loadFolders();
  }

  Future<void> updateFolder(Folder folder) async {
    await _repository.updateFolder(folder);
    await loadFolders();
  }

  Future<void> deleteFolder(String id) async {
    await _repository.deleteFolder(id);
    await loadFolders();
  }
}

final folderProvider = StateNotifierProvider<FolderNotifier, AsyncValue<List<Folder>>>((ref) {
  final repository = ref.watch(folderRepositoryProvider);
  return FolderNotifier(repository);
});

final subfoldersProvider = FutureProvider.family<List<Folder>, String>((ref, parentId) async {
  final repository = ref.watch(folderRepositoryProvider);
  return repository.getSubfolders(parentId);
});
