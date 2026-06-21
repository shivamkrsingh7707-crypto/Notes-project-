import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/theme_provider.dart';
import '../../providers/session_provider.dart';
import '../../models/session.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_constants.dart';

class CodingNotesScreen extends ConsumerStatefulWidget {
  const CodingNotesScreen({super.key});

  @override
  ConsumerState<CodingNotesScreen> createState() => _CodingNotesScreenState();
}

class _CodingNotesScreenState extends ConsumerState<CodingNotesScreen> {
  int _selectedLanguage = 0;

  final Map<String, String> _codeSnippets = {
    'Python': 'def hello_world():\n    print("Hello, World!")\n\nhello_world()',
    'C': '#include <stdio.h>\n\nint main() {\n    printf("Hello, World!\\n");\n    return 0;\n}',
    'C++': '#include <iostream>\nusing namespace std;\n\nint main() {\n    cout << "Hello, World!" << endl;\n    return 0;\n}',
    'Java': 'public class HelloWorld {\n    public static void main(String[] args) {\n        System.out.println("Hello, World!");\n    }\n}',
    'JavaScript': 'function helloWorld() {\n    console.log("Hello, World!");\n}\n\nhelloWorld();',
    'HTML': '<!DOCTYPE html>\n<html>\n<head>\n    <title>Hello</title>\n</head>\n<body>\n    <h1>Hello, World!</h1>\n</body>\n</html>',
    'CSS': 'body {\n    font-family: system-ui;\n    margin: 0;\n    padding: 20px;\n    background: #f5f5f5;\n}',
    'SQL': 'SELECT * FROM users\nWHERE active = 1\nORDER BY created_at DESC\nLIMIT 10;',
    'Dart': 'void main() {\n  print("Hello, World!");\n}',
    'Kotlin': 'fun main() {\n    println("Hello, World!")\n}',
  };

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider);
    final isDark = theme.mode != AppThemeMode.light;
    final language = AppConstants.codingLanguages[_selectedLanguage];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Text(
                    AppStrings.codingNotes,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.more_vert, size: 20),
                  ),
                ],
              ),
            ),

            // Language Tabs
            Container(
              height: 44,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: AppConstants.codingLanguages.length,
                itemBuilder: (context, index) {
                  final lang = AppConstants.codingLanguages[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _LanguageTab(
                      label: lang,
                      isSelected: _selectedLanguage == index,
                      onTap: () =>
                          setState(() => _selectedLanguage = index),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Code Editor Area
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(theme.borderRadius + 4),
                  color: isDark
                      ? const Color(0xFF1E1E2E)
                      : const Color(0xFFF8F9FA),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Editor Tab Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.03)
                            : Colors.black.withOpacity(0.03),
                        border: Border(
                          bottom: BorderSide(
                            color: isDark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.black.withOpacity(0.06),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          _EditorTab(
                            label: 'main.${language.toLowerCase().substring(0, language.length > 3 ? 3 : language.length)}',
                            isActive: true,
                            onClose: () {},
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: theme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              language,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: theme.primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Line numbers + code
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Line numbers
                          Container(
                            width: 44,
                            padding: const EdgeInsets.only(
                              top: 12,
                              right: 8,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(
                                _codeSnippets[language]!
                                    .split('\n')
                                    .length,
                                (i) => Text(
                                  '${i + 1}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: isDark
                                            ? Colors.white24
                                            : Colors.black26,
                                        fontFamily: 'monospace',
                                        height: 1.6,
                                        fontSize: 13,
                                      ),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            color: isDark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.black.withOpacity(0.06),
                          ),
                          // Code
                          Expanded(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(12),
                              child: _buildSyntaxHighlighted(
                                _codeSnippets[language]!,
                                language,
                                context,
                                isDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Bottom status bar
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.03)
                            : Colors.black.withOpacity(0.03),
                        border: Border(
                          top: BorderSide(
                            color: isDark
                                ? Colors.white.withOpacity(0.08)
                                : Colors.black.withOpacity(0.06),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Ln 1, Col 1',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black38,
                                  fontFamily: 'monospace',
                                ),
                          ),
                          const Spacer(),
                          Text(
                            'UTF-8',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black38,
                                  fontFamily: 'monospace',
                                ),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'Spaces: 4',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.black38,
                                  fontFamily: 'monospace',
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.play_arrow),
      ),
    );
  }

  Widget _buildSyntaxHighlighted(
    String code,
    String language,
    BuildContext context,
    bool isDark,
  ) {
    final keywords = {
      'Python': [
        'def', 'return', 'if', 'else', 'elif', 'for', 'while',
        'import', 'from', 'class', 'print', 'True', 'False', 'None',
        'in', 'not', 'and', 'or', 'is', 'as', 'with', 'try', 'except',
      ],
      'Dart': [
        'void', 'main', 'print', 'var', 'final', 'const', 'class',
        'if', 'else', 'for', 'while', 'return', 'import', 'true', 'false',
        'int', 'String', 'double', 'bool', 'dynamic', 'new', 'this',
      ],
      'other': [
        'int', 'return', 'if', 'else', 'for', 'while', 'class', 'public',
        'private', 'static', 'void', 'const', 'var', 'import', 'include',
        'using', 'namespace', 'function', 'let', 'const', 'var', 'true',
        'false', 'null', 'new', 'this', 'cout', 'cin', 'printf', 'scanf',
        'System', 'out', 'println', 'String', 'int', 'double', 'bool',
      ],
    };

    final allKeywords = {...keywords['Python']!, ...keywords['Dart']!, ...keywords['other']!};

    final spans = <InlineSpan>[];
    final words = code.split(RegExp(r'(\s+|[(){}[\].,;:"\'\\/!@#$%^&*+=<>?|~`-])'));

    final keywordColor = isDark ? const Color(0xFF569CD6) : const Color(0xFF0000FF);
    final stringColor = isDark ? const Color(0xFFCE9178) : const Color(0xFFA31515);
    final commentColor = isDark ? const Color(0xFF6A9955) : const Color(0xFF008000);
    final numberColor = isDark ? const Color(0xFFB5CEA8) : const Color(0xFF098658);
    final defaultColor = isDark ? const Color(0xFFD4D4D4) : const Color(0xFF1A1A2E);
    final punctuationColor = isDark ? const Color(0xFFD4D4D4) : const Color(0xFF1A1A2E);

    bool inString = false;
    String stringDelimiter = '';

    for (final word in words) {
      if (word.isEmpty) continue;

      if (inString) {
        final endIndex = word.indexOf(stringDelimiter);
        if (endIndex != -1) {
          spans.add(TextSpan(
            text: word.substring(0, endIndex + 1),
            style: TextStyle(color: stringColor, fontFamily: 'monospace', fontSize: 13, height: 1.6),
          ));
          spans.add(TextSpan(
            text: word.substring(endIndex + 1),
            style: TextStyle(color: defaultColor, fontFamily: 'monospace', fontSize: 13, height: 1.6),
          ));
          inString = false;
        } else {
          spans.add(TextSpan(
            text: word,
            style: TextStyle(color: stringColor, fontFamily: 'monospace', fontSize: 13, height: 1.6),
          ));
        }
        continue;
      }

      if (word.startsWith('"') || word.startsWith("'")) {
        inString = true;
        stringDelimiter = word[0];
        final endIndex = word.indexOf(stringDelimiter, 1);
        if (endIndex != -1) {
          spans.add(TextSpan(
            text: word,
            style: TextStyle(color: stringColor, fontFamily: 'monospace', fontSize: 13, height: 1.6),
          ));
          inString = false;
        } else {
          spans.add(TextSpan(
            text: word,
            style: TextStyle(color: stringColor, fontFamily: 'monospace', fontSize: 13, height: 1.6),
          ));
        }
        continue;
      }

      if (word.startsWith('#')) {
        spans.add(TextSpan(
          text: word,
          style: TextStyle(color: commentColor, fontFamily: 'monospace', fontSize: 13, height: 1.6),
        ));
        continue;
      }

      if (word.startsWith('//')) {
        spans.add(TextSpan(
          text: word,
          style: TextStyle(color: commentColor, fontFamily: 'monospace', fontSize: 13, height: 1.6),
        ));
        continue;
      }

      Color color;
      if (allKeywords.contains(word)) {
        color = keywordColor;
      } else if (RegExp(r'^\d+\.?\d*$').hasMatch(word)) {
        color = numberColor;
      } else if (RegExp(r'^[(){}[\].,;:\-+*/%=<>!&|^~?@]$').hasMatch(word)) {
        color = punctuationColor;
      } else {
        color = defaultColor;
      }

      spans.add(TextSpan(
        text: word,
        style: TextStyle(color: color, fontFamily: 'monospace', fontSize: 13, height: 1.6),
      ));
    }

    return RichText(text: TextSpan(children: spans));
  }
}

class _LanguageTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
              : (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05)),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                : (isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.1)),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : (isDark ? Colors.white70 : Colors.black54),
              ),
        ),
      ),
    );
  }
}

class _EditorTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onClose;

  const _EditorTab({
    required this.label,
    required this.isActive,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isActive
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.description,
            size: 14,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onClose,
            child: Icon(
              Icons.close,
              size: 14,
              color: isDark ? Colors.white38 : Colors.black38,
            ),
          ),
        ],
      ),
    );
  }
}
