import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/theme_provider.dart';
import '../../providers/folder_provider.dart';
import '../../providers/note_provider.dart';
import '../../models/folder.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../study_notes/note_editor_screen.dart';

class ExplorerScreen extends ConsumerWidget {
  const ExplorerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final isDark = theme.mode != AppThemeMode.light;
    final foldersAsync = ref.watch(folderProvider);
    final notesAsync = ref.watch(noteProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              floating: true,
              title: Text(
                'Explorer',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.create_new_folder_outlined),
                  onPressed: () => _showCreateFolderDialog(context, ref),
                ),
              ],
            ),

            // Folders section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(
                  'Folders',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),

            foldersAsync.when(
              data: (folders) {
                if (folders.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: GlassCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(
                              Icons.folder_open,
                              size: 40,
                              color: isDark
                                  ? Colors.white24
                                  : Colors.black26,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No folders yet',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black45,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.4,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final folder = folders[index];
                        return _FolderCard(folder: folder);
                      },
                      childCount: folders.length,
                    ),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
            ),

            // All Notes section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(
                  'All Notes',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),

            notesAsync.when(
              data: (notes) {
                if (notes.isEmpty) {
                  return const SliverToBoxAdapter(child: SizedBox());
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final note = notes[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GlassCard(
                            padding: const EdgeInsets.all(14),
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        NoteEditorScreen(note: note),
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(12),
                                      color: note.isFavorite
                                          ? Colors.amber
                                              .withOpacity(0.15)
                                          : theme.primaryColor
                                              .withOpacity(0.1),
                                    ),
                                    child: Icon(
                                      note.isFavorite
                                          ? Icons.star
                                          : Icons
                                              .description_outlined,
                                      color: note.isFavorite
                                          ? Colors.amber
                                          : theme.primaryColor,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          note.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight:
                                                    FontWeight.w600,
                                              ),
                                          maxLines: 1,
                                          overflow:
                                              TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${note.type} · ${note.tags.isNotEmpty ? note.tags.join(', ') : 'No tags'}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                color: isDark
                                                    ? Colors.white38
                                                    : Colors.black38,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (note.isPinned)
                                    Icon(
                                      Icons.push_pin,
                                      size: 16,
                                      color: isDark
                                          ? Colors.white38
                                          : Colors.black26,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      childCount: notes.length,
                    ),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(child: SizedBox()),
              error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateFolderDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Folder'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Folder name',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(folderProvider.notifier).addFolder(
                      Folder(
                        id: DateTime.now()
                            .millisecondsSinceEpoch
                            .toString(),
                        name: controller.text.trim(),
                        createdAt: DateTime.now(),
                        updatedAt: DateTime.now(),
                      ),
                    );
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _FolderCard extends StatelessWidget {
  final Folder folder;
  const _FolderCard({required this.folder});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: (folder.color != null
                      ? Color(folder.color!)
                      : Theme.of(context).colorScheme.primary)
                  .withOpacity(0.15),
            ),
            child: Icon(
              _getIcon(folder.icon),
              color: folder.color != null
                  ? Color(folder.color!)
                  : Theme.of(context).colorScheme.primary,
              size: 24,
            ),
          ),
          const Spacer(),
          Text(
            folder.name,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            folder.type,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon(String? icon) {
    switch (icon) {
      case 'study':
        return Icons.menu_book;
      case 'code':
        return Icons.code;
      case 'math':
        return Icons.functions;
      case 'science':
        return Icons.science;
      default:
        return Icons.folder;
    }
  }
}
