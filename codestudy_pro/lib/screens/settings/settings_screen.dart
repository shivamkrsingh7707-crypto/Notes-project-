import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/theme_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/theme_colors.dart';
import '../../core/widgets/common_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final isDark = theme.mode != AppThemeMode.light;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              title: Text(
                'Settings',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),

            // Appearance
            SliverToBoxAdapter(
              child: _SettingsSection(
                title: 'Appearance',
                children: [
                  // Theme Mode
                  _SettingsTile(
                    icon: Icons.palette_outlined,
                    title: 'Theme',
                    subtitle: _getThemeName(theme.mode),
                    onTap: () => _showThemeSheet(context, ref),
                  ),
                  _SettingsTile(
                    icon: Icons.color_lens_outlined,
                    title: 'Accent Color',
                    subtitle: theme.colors.name,
                    onTap: () => _showColorSheet(context, ref),
                  ),
                  _SettingsTile(
                    icon: Icons.font_download_outlined,
                    title: 'Font',
                    subtitle: theme.fontFamily,
                    onTap: () => _showFontSheet(context, ref),
                  ),
                  _SettingsTile(
                    icon: Icons.rounded_corner,
                    title: 'Border Radius',
                    subtitle: '${theme.borderRadius.toInt()}px',
                    onTap: () => _showRadiusSheet(context, ref),
                  ),
                ],
              ),
            ),

            // Editor
            SliverToBoxAdapter(
              child: _SettingsSection(
                title: 'Editor',
                children: [
                  _SettingsTile(
                    icon: Icons.code,
                    title: 'Editor Settings',
                    subtitle: 'Font size, line spacing, ligatures',
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.save,
                    title: 'Auto Save',
                    subtitle: 'Enabled',
                    trailing: Switch.adaptive(
                      value: true,
                      onChanged: (v) {},
                    ),
                  ),
                ],
              ),
            ),

            // Security
            SliverToBoxAdapter(
              child: _SettingsSection(
                title: 'Security',
                children: [
                  _SettingsTile(
                    icon: Icons.lock_outline,
                    title: 'App Lock',
                    subtitle: 'Disabled',
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.fingerprint,
                    title: 'Fingerprint Lock',
                    subtitle: 'Disabled',
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.pin_outlined,
                    title: 'PIN Lock',
                    subtitle: 'Not set',
                    onTap: () {},
                  ),
                ],
              ),
            ),

            // Backup & Data
            SliverToBoxAdapter(
              child: _SettingsSection(
                title: 'Backup & Data',
                children: [
                  _SettingsTile(
                    icon: Icons.backup_outlined,
                    title: 'Local Backup',
                    subtitle: 'Create a complete backup',
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.restore_outlined,
                    title: 'Restore',
                    subtitle: 'Restore from backup',
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.file_upload_outlined,
                    title: 'Export All Notes',
                    subtitle: 'PDF, TXT, JSON, Markdown',
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.file_download_outlined,
                    title: 'Import Notes',
                    subtitle: 'Import from files',
                    onTap: () {},
                  ),
                ],
              ),
            ),

            // Handwriting
            SliverToBoxAdapter(
              child: _SettingsSection(
                title: 'Handwriting',
                children: [
                  _SettingsTile(
                    icon: Icons.edit,
                    title: 'Pen Settings',
                    subtitle: 'Default pen, color, thickness',
                    onTap: () {},
                  ),
                  _SettingsTile(
                    icon: Icons.gesture,
                    title: 'Palm Rejection',
                    subtitle: 'Enabled',
                    trailing: Switch.adaptive(
                      value: true,
                      onChanged: (v) {},
                    ),
                  ),
                ],
              ),
            ),

            // About
            SliverToBoxAdapter(
              child: _SettingsSection(
                title: 'About',
                children: [
                  _SettingsTile(
                    icon: Icons.info_outline,
                    title: 'Version',
                    subtitle: AppConstants.appVersion,
                  ),
                  _SettingsTile(
                    icon: Icons.code,
                    title: 'Built with Flutter',
                    subtitle: 'Offline-first architecture',
                  ),
                ],
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  String _getThemeName(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return 'Light';
      case AppThemeMode.dark:
        return 'Dark';
      case AppThemeMode.amoled:
        return 'AMOLED';
    }
  }

  void _showThemeSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SettingsSheet(
        title: 'Choose Theme',
        children: AppThemeMode.values.map((mode) {
          final name = _getThemeName(mode);
          final isSelected = ref.watch(themeProvider).mode == mode;
          return ListTile(
            leading: Icon(
              mode == AppThemeMode.light
                  ? Icons.light_mode
                  : mode == AppThemeMode.dark
                      ? Icons.dark_mode
                      : Icons.contrast,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            title: Text(name),
            trailing: isSelected
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            onTap: () {
              ref.read(themeProvider.notifier).setMode(mode);
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }

  void _showColorSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SettingsSheet(
        title: 'Accent Color',
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: AppThemeColors.presets.map((c) {
              final isSelected = ref.watch(themeProvider).colors.name == c.name;
              return GestureDetector(
                onTap: () {
                  ref.read(themeProvider.notifier).setColors(c);
                  Navigator.pop(ctx);
                },
                child: Container(
                  width: (MediaQuery.of(ctx).size.width - 80) / 3,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Color(c.primaryValue).withOpacity(0.1),
                    border: Border.all(
                      color: isSelected
                          ? Color(c.primaryValue)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Color(c.primaryValue),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        c.name,
                        style: Theme.of(context).textTheme.labelSmall,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showFontSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SettingsSheet(
        title: 'Choose Font',
        children: [
          'Inter',
          'Roboto',
          'Poppins',
          'Playfair Display',
          'JetBrains Mono',
        ].map((font) {
          final isSelected = ref.watch(themeProvider).fontFamily == font;
          return ListTile(
            title: Text(
              font,
              style: TextStyle(fontFamily: font),
            ),
            trailing: isSelected
                ? Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
            onTap: () {
              ref.read(themeProvider.notifier).setFontFamily(font);
              Navigator.pop(ctx);
            },
          );
        }).toList(),
      ),
    );
  }

  void _showRadiusSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _SettingsSheet(
        title: 'Border Radius',
        children: [
          Slider(
            value: ref.watch(themeProvider).borderRadius,
            min: 4,
            max: 24,
            divisions: 10,
            label: '${ref.watch(themeProvider).borderRadius.toInt()}px',
            onChanged: (v) {
              ref.read(themeProvider.notifier).setBorderRadius(v);
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('4px',
                    style: Theme.of(context).textTheme.labelSmall),
                Text('24px',
                    style: Theme.of(context).textTheme.labelSmall),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GlassCard(
            padding: EdgeInsets.zero,
            child: Column(children: children),
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isDark ? Colors.white60 : Colors.black54,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isDark ? Colors.white38 : Colors.black38,
                        ),
                  ),
                ],
              ),
            ),
            trailing ??
                (onTap != null
                    ? Icon(
                        Icons.chevron_right,
                        size: 20,
                        color: isDark ? Colors.white38 : Colors.black26,
                      )
                    : const SizedBox()),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSheet({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF1E1E2E)
            : const Color(0xFFF8F9FA),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: isDark ? Colors.white24 : Colors.black12,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
