import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../core/constants/theme_colors.dart';

class ThemeNotifier extends StateNotifier<AppTheme> {
  ThemeNotifier() : super(const AppTheme());

  void setMode(AppThemeMode mode) {
    state = state.copyWith(mode: mode);
  }

  void setColors(AppThemeColors colors) {
    state = state.copyWith(colors: colors);
  }

  void setFontFamily(String fontFamily) {
    state = state.copyWith(fontFamily: fontFamily);
  }

  void setBorderRadius(double borderRadius) {
    state = state.copyWith(borderRadius: borderRadius);
  }

  void toggleMode() {
    switch (state.mode) {
      case AppThemeMode.light:
        state = state.copyWith(mode: AppThemeMode.dark);
      case AppThemeMode.dark:
        state = state.copyWith(mode: AppThemeMode.amoled);
      case AppThemeMode.amoled:
        state = state.copyWith(mode: AppThemeMode.light);
    }
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, AppTheme>((ref) {
  return ThemeNotifier();
});
