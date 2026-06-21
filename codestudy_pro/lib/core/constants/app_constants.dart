class AppConstants {
  AppConstants._();

  static const String appName = 'CodeStudy Pro';
  static const String appVersion = '1.0.0';
  static const String dbName = 'codestudy_pro.db';
  static const int dbVersion = 1;

  static const double defaultBorderRadius = 12.0;
  static const double cardBorderRadius = 16.0;
  static const double buttonBorderRadius = 14.0;
  static const double inputBorderRadius = 10.0;

  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration themeAnimationDuration = Duration(milliseconds: 600);

  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;

  static const List<String> codingFonts = [
    'JetBrains Mono',
    'Fira Code',
    'Cascadia Code',
    'Source Code Pro',
    'Consolas',
  ];

  static const List<String> codingLanguages = [
    'Python',
    'C',
    'C++',
    'Java',
    'JavaScript',
    'HTML',
    'CSS',
    'SQL',
    'Dart',
    'Kotlin',
  ];
}
