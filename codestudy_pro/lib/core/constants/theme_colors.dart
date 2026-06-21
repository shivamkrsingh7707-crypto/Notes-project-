class AppThemeColors {
  final String name;
  final int primaryValue;
  final int secondaryValue;
  final int surfaceValue;
  final int textValue;
  final int accentValue;

  const AppThemeColors({
    required this.name,
    required this.primaryValue,
    required this.secondaryValue,
    required this.surfaceValue,
    required this.textValue,
    required this.accentValue,
  });

  static const List<AppThemeColors> presets = [
    AppThemeColors(
      name: 'Ocean Blue',
      primaryValue: 0xFF2196F3,
      secondaryValue: 0xFF03DAC6,
      surfaceValue: 0xFFF5F5F5,
      textValue: 0xFF1A1A2E,
      accentValue: 0xFF7C4DFF,
    ),
    AppThemeColors(
      name: 'Forest Green',
      primaryValue: 0xFF4CAF50,
      secondaryValue: 0xFF8BC34A,
      surfaceValue: 0xFFF1F8E9,
      textValue: 0xFF1B5E20,
      accentValue: 0xFF009688,
    ),
    AppThemeColors(
      name: 'Sunset Orange',
      primaryValue: 0xFFFF7043,
      secondaryValue: 0xFFFFAB91,
      surfaceValue: 0xFFFBE9E7,
      textValue: 0xFF3E2723,
      accentValue: 0xFFE91E63,
    ),
    AppThemeColors(
      name: 'Royal Purple',
      primaryValue: 0xFF7C4DFF,
      secondaryValue: 0xFFB388FF,
      surfaceValue: 0xFFF3E5F5,
      textValue: 0xFF311B92,
      accentValue: 0xFF536DFE,
    ),
    AppThemeColors(
      name: 'Midnight',
      primaryValue: 0xFF1A237E,
      secondaryValue: 0xFF536DFE,
      surfaceValue: 0xFFE8EAF6,
      textValue: 0xFF1A237E,
      accentValue: 0xFF00BCD4,
    ),
  ];
}
