import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/theme_colors.dart';

enum AppThemeMode { light, dark, amoled }

class AppTheme {
  final AppThemeMode mode;
  final AppThemeColors colors;
  final String fontFamily;
  final double borderRadius;

  const AppTheme({
    this.mode = AppThemeMode.light,
    this.colors = AppThemeColors.presets[0],
    this.fontFamily = 'Inter',
    this.borderRadius = 12.0,
  });

  AppTheme copyWith({
    AppThemeMode? mode,
    AppThemeColors? colors,
    String? fontFamily,
    double? borderRadius,
  }) {
    return AppTheme(
      mode: mode ?? this.mode,
      colors: colors ?? this.colors,
      fontFamily: fontFamily ?? this.fontFamily,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }

  Color get primaryColor => Color(colors.primaryValue);
  Color get secondaryColor => Color(colors.secondaryValue);
  Color get accentColor => Color(colors.accentValue);

  ThemeData toThemeData() {
    final isDark = mode != AppThemeMode.light;
    final isAmoled = mode == AppThemeMode.amoled;
    final primary = primaryColor;
    final secondary = secondaryColor;

    final Color surface;
    final Color background;
    final Color onSurface;
    final Color onBackground;
    final Color surfaceContainer;

    if (isAmoled) {
      surface = const Color(0xFF000000);
      background = const Color(0xFF000000);
      onSurface = const Color(0xFFE0E0E0);
      onBackground = const Color(0xFFE0E0E0);
      surfaceContainer = const Color(0xFF1A1A1A);
    } else if (isDark) {
      surface = const Color(0xFF1E1E2E);
      background = const Color(0xFF16162A);
      onSurface = const Color(0xFFE0E0E0);
      onBackground = const Color(0xFFE0E0E0);
      surfaceContainer = const Color(0xFF2A2A3E);
    } else {
      surface = const Color(0xFFF8F9FA);
      background = const Color(0xFFF0F2F5);
      onSurface = const Color(0xFF1A1A2E);
      onBackground = const Color(0xFF1A1A2E);
      surfaceContainer = const Color(0xFFFFFFFF);
    }

    final textTheme = GoogleFonts.getTextTheme(
      fontFamily,
      isDark
          ? ThemeData.dark().textTheme
          : ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        onPrimary: isDark ? Colors.black : Colors.white,
        secondary: secondary,
        onSecondary: isDark ? Colors.black : Colors.white,
        error: const Color(0xFFEF5350),
        onError: Colors.white,
        surface: surface,
        onSurface: onSurface,
      ),
      textTheme: textTheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: onSurface,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: onSurface),
      ),
      cardTheme: CardThemeData(
        color: surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius + 4),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius - 2),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius - 2),
          borderSide: BorderSide(
            color: onSurface.withOpacity(0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadius - 2),
          borderSide: BorderSide(color: primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        labelStyle: TextStyle(color: onSurface.withOpacity(0.7)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: isDark ? Colors.black : Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: BorderSide(color: primary.withOpacity(0.3)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: isDark ? Colors.black : Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius + 4),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceContainer,
        selectedItemColor: primary,
        unselectedItemColor: onSurface.withOpacity(0.5),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius + 8),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: onSurface.withOpacity(0.08),
        thickness: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: primary.withOpacity(0.2),
        labelStyle: TextStyle(color: onSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius - 4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceContainer,
        contentTextStyle: TextStyle(color: onSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: surfaceContainer,
      ),
    );
  }
}
