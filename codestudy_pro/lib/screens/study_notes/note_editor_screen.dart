import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/theme_provider.dart';
import '../../models/note.dart';
import '../../core/theme/app_theme.dart';

class NoteEditorScreen extends ConsumerStatefulWidget {
  final Note note;
  const NoteEditorScreen({super.key, required this.note});

  @override
  ConsumerState<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends ConsumerState<NoteEditorScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  bool _showFormatting = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: widget.note.content);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final isDark = theme.mode != AppThemeMode.light;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        hintText: 'Note title...',
                        border: InputBorder.none,
                        filled: false,
                        hintStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: isDark ? Colors.white30 : Colors.black26,
                            ),
                      ),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _showFormatting = !_showFormatting),
                    icon: Icon(
                      _showFormatting ? Icons.format_bold : Icons.format_bold_outlined,
                    ),
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.more_vert),
                  ),
                ],
              ),
            ),

            // Formatting Toolbar
            if (_showFormatting)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.black.withOpacity(0.03),
                  border: Border(
                    bottom: BorderSide(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.05),
                    ),
                  ),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FormatButton(icon: Icons.format_bold, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.format_italic, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.format_underline, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.format_strikethrough, onTap: () {}),
                      const SizedBox(width: 8),
                      Container(
                        width: 1,
                        height: 24,
                        color: isDark ? Colors.white12 : Colors.black12,
                      ),
                      const SizedBox(width: 8),
                      _FormatButton(icon: Icons.format_list_bulleted, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.format_list_numbered, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.checklist, onTap: () {}),
                      const SizedBox(width: 8),
                      Container(
                        width: 1,
                        height: 24,
                        color: isDark ? Colors.white12 : Colors.black12,
                      ),
                      const SizedBox(width: 8),
                      _FormatButton(icon: Icons.title, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.format_quote, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.table_chart, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.image, onTap: () {}),
                      const SizedBox(width: 4),
                      _FormatButton(icon: Icons.draw, onTap: () {}),
                    ],
                  ),
                ),
              ),

            // Editor
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(theme.borderRadius + 8),
                  color: isDark
                      ? Colors.white.withOpacity(0.03)
                      : Colors.white,
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                  ),
                ),
                child: TextField(
                  controller: _contentController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: InputDecoration(
                    hintText: 'Start writing your notes here...',
                    border: InputBorder.none,
                    filled: false,
                    hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: isDark ? Colors.white20 : Colors.black20,
                        ),
                  ),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        height: 1.8,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormatButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _FormatButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.black.withOpacity(0.03),
          ),
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }
}
