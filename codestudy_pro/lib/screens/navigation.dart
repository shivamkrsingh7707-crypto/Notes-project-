import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:animations/animations.dart';
import '../providers/theme_provider.dart';
import '../core/theme/app_theme.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/study_notes/study_notes_screen.dart';
import '../screens/coding_notes/coding_notes_screen.dart';
import '../screens/productivity/productivity_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../core/constants/app_strings.dart';

final currentPageProvider = StateProvider<int>((ref) => 0);
final isDrawerOpenProvider = StateProvider<bool>((ref) => false);

class AppNavigation extends ConsumerStatefulWidget {
  const AppNavigation({super.key});

  @override
  ConsumerState<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends ConsumerState<AppNavigation>
    with SingleTickerProviderStateMixin {
  late AnimationController _themeAnimController;
  late Animation<double> _themeAnim;

  @override
  void initState() {
    super.initState();
    _themeAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _themeAnim = CurvedAnimation(
      parent: _themeAnimController,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _themeAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = ref.watch(currentPageProvider);

    final screens = [
      const DashboardScreen(),
      const StudyNotesScreen(),
      const CodingNotesScreen(),
      const ProductivityScreen(),
      const SettingsScreen(),
    ];

    final navItems = [
      ('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
      ('Study', Icons.menu_book_outlined, Icons.menu_book),
      ('Code', Icons.code_outlined, Icons.code),
      ('Focus', Icons.timer_outlined, Icons.timer),
      ('Settings', Icons.settings_outlined, Icons.settings),
    ];

    return Scaffold(
      extendBody: true,
      body: PageTransitionSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (
          Widget child,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
        ) {
          return FadeThroughTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            child: child,
          );
        },
        child: screens[currentPage],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(left: 12, right: 12, bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BottomNavigationBar(
            currentIndex: currentPage,
            onTap: (index) {
              ref.read(currentPageProvider.notifier).state = index;
            },
            items: navItems
                .map(
                  (item) => BottomNavigationBarItem(
                    icon: Icon(item.$2),
                    activeIcon: Icon(item.$3),
                    label: item.$1,
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
}
