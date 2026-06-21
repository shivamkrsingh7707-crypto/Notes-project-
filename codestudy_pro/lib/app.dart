import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'screens/navigation.dart';

class CodeStudyApp extends ConsumerWidget {
  const CodeStudyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);

    return MaterialApp(
      title: 'CodeStudy Pro',
      debugShowCheckedModeBanner: false,
      theme: theme.toThemeData(),
      home: const AppNavigation(),
    );
  }
}
