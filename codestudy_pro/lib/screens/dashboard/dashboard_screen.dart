import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/theme_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/session_provider.dart';
import '../../models/note.dart';
import '../../models/task.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/navigation_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final isDark = theme.mode != AppThemeMode.light;
    final size = MediaQuery.of(context).size;
    final isTablet = size.width > 600;
    final today = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Premium App Bar
            SliverAppBar(
              pinned: false,
              floating: true,
              expandedHeight: 140,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        theme.primaryColor.withOpacity(0.15),
                        theme.secondaryColor.withOpacity(0.08),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 40, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.auto_stories,
                                color: theme.primaryColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CodeStudy Pro',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                Text(
                                  today,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: isDark
                                            ? Colors.white60
                                            : Colors.black45,
                                      ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // Theme toggle button
                            _ThemeToggleButton(
                              onTap: () {
                                ref.read(themeProvider.notifier).toggleMode();
                              },
                            ),
                            const SizedBox(width: 8),
                            // Search button
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withOpacity(0.1)
                                    : Colors.black.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.search_outlined,
                                color: isDark ? Colors.white70 : Colors.black54,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Stats Cards
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: SizedBox(
                  height: 100,
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.menu_book_rounded,
                          label: 'Study',
                          value: ref.watch(todayStudyMinutesProvider).when(
                                data: (m) => '${m}m',
                                loading: () => '--',
                                error: (_, __) => '0m',
                              ),
                          color: theme.primaryColor,
                          onTap: () =>
                              ref.read(currentPageProvider.notifier).state = 1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.code_rounded,
                          label: 'Coding',
                          value: ref
                              .watch(codingProjectsProvider)
                              .when(
                                data: (p) => '${p.length}',
                                loading: () => '--',
                                error: (_, __) => '0',
                              ),
                          color: theme.secondaryColor,
                          onTap: () =>
                              ref.read(currentPageProvider.notifier).state = 2,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.checklist_rounded,
                          label: 'Tasks',
                          value: ref.watch(incompleteTasksProvider).when(
                                data: (t) => '${t.length}',
                                loading: () => '--',
                                error: (_, __) => '0',
                              ),
                          color: theme.accentColor,
                          onTap: () =>
                              ref.read(currentPageProvider.notifier).state = 3,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.auto_awesome,
                          label: 'Notes',
                          value: ref.watch(noteProvider).when(
                                data: (n) => '${n.length}',
                                loading: () => '--',
                                error: (_, __) => '0',
                              ),
                          color: Colors.amber,
                          onTap: () =>
                              ref.read(currentPageProvider.notifier).state = 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Quick Access
            SliverToBoxAdapter(
              child: SectionHeader(
                title: AppStrings.quickAccess,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _QuickAccessChip(
                        icon: Icons.add,
                        label: 'New Note',
                        color: theme.primaryColor,
                        onTap: () {
                          ref.read(noteProvider.notifier).addNote(
                                Note(
                                  id: DateTime.now()
                                      .millisecondsSinceEpoch
                                      .toString(),
                                  createdAt: DateTime.now(),
                                  updatedAt: DateTime.now(),
                                ),
                              );
                        },
                      ),
                      const SizedBox(width: 8),
                      _QuickAccessChip(
                        icon: Icons.create_new_folder,
                        label: 'New Folder',
                        color: theme.secondaryColor,
                        onTap: () {},
                      ),
                      const SizedBox(width: 8),
                      _QuickAccessChip(
                        icon: Icons.task_alt,
                        label: 'Add Task',
                        color: theme.accentColor,
                        onTap: () {},
                      ),
                      const SizedBox(width: 8),
                      _QuickAccessChip(
                        icon: Icons.timer,
                        label: 'Focus',
                        color: Colors.orange,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Recent Notes
            SliverToBoxAdapter(
              child: SectionHeader(
                title: AppStrings.recentNotes,
                onSeeAll: () {},
              ),
            ),
            ref.watch(recentNotesProvider).when(
                  data: (notes) {
                    if (notes.isEmpty) {
                      return SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: GlassCard(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.note_add_outlined,
                                  size: 40,
                                  color: isDark
                                      ? Colors.white24
                                      : Colors.black26,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  AppStrings.noNotes,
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
                    return SliverToBoxAdapter(
                      child: SizedBox(
                        height: 180,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: notes.length.clamp(0, 5),
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            return _NoteCard(note: note);
                          },
                        ),
                      ),
                    );
                  },
                  loading: () => SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: SizedBox(
                        height: 180,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: 3,
                          itemBuilder: (_, __) => const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: ShimmerLoading(
                              height: 180,
                              width: 160,
                              borderRadius: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
                ),

            // Pinned Notes
            SliverToBoxAdapter(
              child: SectionHeader(
                title: AppStrings.pinnedNotes,
                onSeeAll: () {},
              ),
            ),
            ref.watch(pinnedNotesProvider).when(
                  data: (notes) {
                    if (notes.isEmpty) {
                      return const SliverToBoxAdapter(child: SizedBox());
                    }
                    return SliverToBoxAdapter(
                      child: SizedBox(
                        height: 160,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: notes.length.clamp(0, 5),
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            return _SmallNoteCard(note: note);
                          },
                        ),
                      ),
                    );
                  },
                  loading: () => const SliverToBoxAdapter(child: SizedBox()),
                  error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
                ),

            // Today's Tasks
            SliverToBoxAdapter(
              child: SectionHeader(
                title: AppStrings.todaysTasks,
                onSeeAll: () {},
              ),
            ),
            ref.watch(todayTasksProvider).when(
                  data: (tasks) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: GlassCard(
                          padding: const EdgeInsets.all(16),
                          child: tasks.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline,
                                        color: theme.primaryColor,
                                        size: 28,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'All tasks completed!',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  children: tasks
                                      .take(4)
                                      .map(
                                        (task) => _TaskTile(task: task),
                                      )
                                      .toList(),
                                ),
                        ),
                      ),
                    );
                  },
                  loading: () => const SliverToBoxAdapter(child: SizedBox()),
                  error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
                ),

            // Bottom spacing for nav bar
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ThemeToggleButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            key: ValueKey(isDark),
            color: isDark ? Colors.white70 : Colors.black54,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.8),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAccessChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAccessChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: color.withOpacity(isDark ? 0.15 : 0.1),
            border: Border.all(
              color: color.withOpacity(isDark ? 0.3 : 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Note note;
  const _NoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (note.isPinned)
                  Icon(
                    Icons.push_pin,
                    size: 16,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                note.content,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark ? Colors.white60 : Colors.black54,
                    ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('MMM d, h:mm a').format(note.updatedAt),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallNoteCard extends StatelessWidget {
  final Note note;
  const _SmallNoteCard({required this.note});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.push_pin,
              size: 16,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
            const Spacer(),
            Text(
              note.title,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d').format(note.updatedAt),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isDark ? Colors.white38 : Colors.black38,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskTile extends ConsumerWidget {
  final Task task;
  const _TaskTile({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => ref.read(taskProvider.notifier).toggleComplete(task.id),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(
              task.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: task.isCompleted
                  ? Colors.green
                  : isDark
                      ? Colors.white54
                      : Colors.black45,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                task.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                      color: task.isCompleted
                          ? (isDark ? Colors.white38 : Colors.black38)
                          : null,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (task.priority == 'high')
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'High',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
