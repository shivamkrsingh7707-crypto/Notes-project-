import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/theme_provider.dart';
import '../../providers/note_provider.dart';
import '../../models/note.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/constants/app_strings.dart';
import 'note_editor_screen.dart';

class StudyNotesScreen extends ConsumerWidget {
  const StudyNotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final isDark = theme.mode != AppThemeMode.light;
    final notesAsync = ref.watch(noteProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              floating: true,
              title: Text(
                AppStrings.studyNotes,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.1)
                        : Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.search_outlined,
                    size: 20,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
              ],
            ),

            // Category Chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _CategoryChip(
                        label: AppStrings.classNotes,
                        icon: Icons.school,
                        isSelected: true,
                      ),
                      const SizedBox(width: 8),
                      _CategoryChip(
                        label: AppStrings.revisionNotes,
                        icon: Icons.replay,
                        isSelected: false,
                      ),
                      const SizedBox(width: 8),
                      _CategoryChip(
                        label: AppStrings.formulaNotes,
                        icon: Icons.functions,
                        isSelected: false,
                      ),
                      const SizedBox(width: 8),
                      _CategoryChip(
                        label: AppStrings.examNotes,
                        icon: Icons.assignment,
                        isSelected: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Notes List
            notesAsync.when(
              data: (notes) {
                final studyNotes =
                    notes.where((n) => n.type == 'study').toList();
                if (studyNotes.isEmpty) {
                  return SliverFillRemaining(
                    child: EmptyStateWidget(
                      message: AppStrings.noNotes,
                      actionLabel: 'Create Study Note',
                      icon: Icons.menu_book_outlined,
                      onAction: () {
                        ref.read(noteProvider.notifier).addNote(
                              Note(
                                id: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                                type: 'study',
                                createdAt: DateTime.now(),
                                updatedAt: DateTime.now(),
                              ),
                            );
                      },
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final note = studyNotes[index];
                        return _NoteListItem(
                          note: note,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NoteEditorScreen(note: note),
                              ),
                            );
                          },
                          onPin: () => ref
                              .read(noteProvider.notifier)
                              .togglePin(note.id),
                          onFavorite: () => ref
                              .read(noteProvider.notifier)
                              .toggleFavorite(note.id),
                          onDelete: () => ref
                              .read(noteProvider.notifier)
                              .deleteNote(note.id),
                        );
                      },
                      childCount: studyNotes.length,
                    ),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, __) => const SliverToBoxAdapter(
                child: Center(child: Text('Error loading notes')),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final note = Note(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            type: 'study',
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          ref.read(noteProvider.notifier).addNote(note);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NoteEditorScreen(note: note),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isSelected
            ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
            : (isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.black.withOpacity(0.05)),
        border: Border.all(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
              : (isDark
                  ? Colors.white.withOpacity(0.1)
                  : Colors.black.withOpacity(0.1)),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : (isDark ? Colors.white60 : Colors.black54),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : (isDark ? Colors.white70 : Colors.black54),
                ),
          ),
        ],
      ),
    );
  }
}

class _NoteListItem extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onPin;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;

  const _NoteListItem({
    required this.note,
    required this.onTap,
    required this.onPin,
    required this.onFavorite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      note.title,
                      style:
                          Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  _NoteAction(
                    icon: note.isPinned
                        ? Icons.push_pin
                        : Icons.push_pin_outlined,
                    onTap: onPin,
                    isActive: note.isPinned,
                  ),
                  const SizedBox(width: 4),
                  _NoteAction(
                    icon: note.isFavorite
                        ? Icons.star
                        : Icons.star_border,
                    onTap: onFavorite,
                    isActive: note.isFavorite,
                  ),
                  const SizedBox(width: 4),
                  _NoteAction(
                    icon: Icons.delete_outline,
                    onTap: onDelete,
                    isActive: false,
                    color: Colors.red,
                  ),
                ],
              ),
              if (note.content.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  note.content,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark ? Colors.white60 : Colors.black54,
                      ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${note.type}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _formatDate(note.updatedAt),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                  ),
                  if (note.tags.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        note.tags.join(', '),
                        style:
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: isDark ? Colors.white38 : Colors.black38,
                                ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _NoteAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;
  final Color? color;

  const _NoteAction({
    required this.icon,
    required this.onTap,
    required this.isActive,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ??
        (isActive
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).brightness == Brightness.dark
                ? Colors.white54
                : Colors.black38);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: effectiveColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: effectiveColor),
      ),
    );
  }
}
