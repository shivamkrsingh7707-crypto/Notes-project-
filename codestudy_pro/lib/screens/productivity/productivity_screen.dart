import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/theme_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/session_provider.dart';
import '../../models/task.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/constants/app_strings.dart';

class ProductivityScreen extends ConsumerStatefulWidget {
  const ProductivityScreen({super.key});

  @override
  ConsumerState<ProductivityScreen> createState() => _ProductivityScreenState();
}

class _ProductivityScreenState extends ConsumerState<ProductivityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Pomodoro
  int _pomodoroMinutes = 25;
  int _pomodoroSeconds = 0;
  int _breakMinutes = 5;
  bool _isRunning = false;
  bool _isBreak = false;
  Timer? _timer;
  int _completedPomodoros = 0;

  // Task
  final _taskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _taskController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startPomodoro() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_pomodoroSeconds == 0) {
          if (_pomodoroMinutes == 0) {
            timer.cancel();
            _isRunning = false;
            if (!_isBreak) {
              _completedPomodoros++;
              _pomodoroMinutes = _breakMinutes;
              _isBreak = true;
            } else {
              _pomodoroMinutes = 25;
              _isBreak = false;
            }
            _pomodoroSeconds = 0;
            return;
          }
          _pomodoroMinutes--;
          _pomodoroSeconds = 59;
        } else {
          _pomodoroSeconds--;
        }
      });
    });
  }

  void _resetPomodoro() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isBreak = false;
      _pomodoroMinutes = 25;
      _pomodoroSeconds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final isDark = theme.mode != AppThemeMode.light;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                AppStrings.productivity,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: theme.primaryColor.withOpacity(0.15),
                ),
                labelColor: theme.primaryColor,
                unselectedLabelColor:
                    isDark ? Colors.white54 : Colors.black45,
                tabs: const [
                  Tab(text: 'Tasks', icon: Icon(Icons.checklist, size: 18)),
                  Tab(text: 'Timer', icon: Icon(Icons.timer, size: 18)),
                  Tab(text: 'Stats', icon: Icon(Icons.bar_chart, size: 18)),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _TasksTab(taskController: _taskController),
                  _PomodoroTab(
                    minutes: _pomodoroMinutes,
                    seconds: _pomodoroSeconds,
                    isRunning: _isRunning,
                    isBreak: _isBreak,
                    completedPomodoros: _completedPomodoros,
                    onStartStop: _startPomodoro,
                    onReset: _resetPomodoro,
                  ),
                  _StatsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TasksTab extends ConsumerWidget {
  final TextEditingController taskController;
  const _TasksTab({required this.taskController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: taskController,
                    decoration: InputDecoration(
                      hintText: 'Add a new task...',
                      border: InputBorder.none,
                      filled: false,
                    ),
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        ref.read(taskProvider.notifier).addTask(
                              Task(
                                id: DateTime.now()
                                    .millisecondsSinceEpoch
                                    .toString(),
                                title: value.trim(),
                                createdAt: DateTime.now(),
                                updatedAt: DateTime.now(),
                              ),
                            );
                        taskController.clear();
                      }
                    },
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (taskController.text.trim().isNotEmpty) {
                      ref.read(taskProvider.notifier).addTask(
                            Task(
                              id: DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                              title: taskController.text.trim(),
                              createdAt: DateTime.now(),
                              updatedAt: DateTime.now(),
                            ),
                          );
                      taskController.clear();
                    }
                  },
                  icon: Icon(
                    Icons.send_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: tasksAsync.when(
            data: (tasks) {
              if (tasks.isEmpty) {
                return const EmptyStateWidget(
                  message: AppStrings.noTasks,
                  icon: Icons.checklist_outlined,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                itemCount: tasks.length,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => ref
                                .read(taskProvider.notifier)
                                .toggleComplete(task.id),
                            child: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: task.isCompleted
                                  ? Colors.green
                                  : (isDark
                                      ? Colors.white54
                                      : Colors.black45),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        decoration: task.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: task.isCompleted
                                            ? (isDark
                                                ? Colors.white38
                                                : Colors.black38)
                                            : null,
                                      ),
                                ),
                                if (task.dueDate != null)
                                  Text(
                                    'Due: ${task.dueDate.toString().split(' ')[0]}',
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
                          if (task.priority == 'high')
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'High',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(
                                      color: Colors.red,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => ref
                                .read(taskProvider.notifier)
                                .deleteTask(task.id),
                            child: Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: isDark ? Colors.white38 : Colors.black38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => const Center(child: Text('Error')),
          ),
        ),
      ],
    );
  }
}

class _PomodoroTab extends StatelessWidget {
  final int minutes;
  final int seconds;
  final bool isRunning;
  final bool isBreak;
  final int completedPomodoros;
  final VoidCallback onStartStop;
  final VoidCallback onReset;

  const _PomodoroTab({
    required this.minutes,
    required this.seconds,
    required this.isRunning,
    required this.isBreak,
    required this.completedPomodoros,
    required this.onStartStop,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final timeStr =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    final progress = isBreak
        ? (minutes / 5.0).clamp(0.0, 1.0)
        : (minutes / 25.0).clamp(0.0, 1.0);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isBreak ? 'Break Time' : 'Focus Session',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: 220,
              height: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 220,
                    height: 220,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 6,
                      backgroundColor:
                          isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isBreak
                            ? Colors.green
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        timeStr,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge
                            ?.copyWith(
                              fontWeight: FontWeight.w300,
                              fontSize: 56,
                              letterSpacing: 2,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isBreak ? 'BREAK' : 'FOCUS',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: isDark ? Colors.white38 : Colors.black38,
                              letterSpacing: 4,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isRunning
                                ? Colors.red
                                : Theme.of(context).colorScheme.primary)
                            .withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FloatingActionButton.large(
                    onPressed: onStartStop,
                    backgroundColor: isRunning
                        ? Colors.red
                        : Theme.of(context).colorScheme.primary,
                    child: Icon(
                      isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                      size: 36,
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                FloatingActionButton(
                  onPressed: onReset,
                  backgroundColor: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.05),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$completedPomodoros pomodoros completed',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsTab extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      children: [
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.studyTracker,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              ref.watch(totalStudyMinutesProvider).when(
                    data: (total) => _StatRow(
                      label: 'Total Study Time',
                      value: '${total ~/ 60}h ${total % 60}m',
                      icon: Icons.access_time,
                    ),
                    loading: () => const ShimmerLoading(height: 20),
                    error: (_, __) => const SizedBox(),
                  ),
              const SizedBox(height: 12),
              ref.watch(todayStudyMinutesProvider).when(
                    data: (today) => _StatRow(
                      label: "Today's Study",
                      value: '${today}m',
                      icon: Icons.today,
                    ),
                    loading: () => const ShimmerLoading(height: 20),
                    error: (_, __) => const SizedBox(),
                  ),
              const SizedBox(height: 12),
              ref.watch(studySessionsProvider).when(
                    data: (sessions) => _StatRow(
                      label: 'Sessions',
                      value: '${sessions.length}',
                      icon: Icons.receipt_long,
                    ),
                    loading: () => const ShimmerLoading(height: 20),
                    error: (_, __) => const SizedBox(),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.codingTracker,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              ref.watch(codingProjectsProvider).when(
                    data: (projects) => _StatRow(
                      label: 'Projects',
                      value: '${projects.length}',
                      icon: Icons.folder_open,
                    ),
                    loading: () => const ShimmerLoading(height: 20),
                    error: (_, __) => const SizedBox(),
                  ),
              const SizedBox(height: 12),
              _StatRow(
                label: 'Languages Used',
                value: '${ref.watch(codingProjectsProvider).valueOrNull?.map((p) => p.language).toSet().length ?? 0}',
                icon: Icons.code,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pomodoro Statistics',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              ref.watch(totalPomodorosProvider).when(
                    data: (total) => _StatRow(
                      label: 'Total Pomodoros',
                      value: '$total',
                      icon: Icons.timer,
                    ),
                    loading: () => const ShimmerLoading(height: 20),
                    error: (_, __) => const SizedBox(),
                  ),
              const SizedBox(height: 12),
              ref.watch(pomodoroSessionsProvider).when(
                    data: (sessions) => _StatRow(
                      label: 'Focus Sessions',
                      value: '${sessions.length}',
                      icon: Icons.receipt_long,
                    ),
                    loading: () => const ShimmerLoading(height: 20),
                    error: (_, __) => const SizedBox(),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.studyTracker,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(7, (i) {
                  final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  final isToday = i == DateTime.now().weekday - 1;
                  return Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: isToday
                              ? Theme.of(context).colorScheme.primary
                              : (isDark
                                  ? Colors.white.withOpacity(0.05)
                                  : Colors.black.withOpacity(0.05)),
                        ),
                        child: Center(
                          child: Text(
                            days[i],
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isToday
                                      ? Colors.white
                                      : (isDark
                                          ? Colors.white54
                                          : Colors.black54),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 4,
                        height: i == 3 ? 16 : 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(
                                i == 3 ? 0.8 : 0.2,
                              ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: isDark ? Colors.white54 : Colors.black54,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}
