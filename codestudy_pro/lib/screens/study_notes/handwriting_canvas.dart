import 'package:flutter/material.dart';
import '../../providers/theme_provider.dart';
import '../../core/theme/app_theme.dart';

class HandwritingCanvas extends StatefulWidget {
  const HandwritingCanvas({super.key});

  @override
  State<HandwritingCanvas> createState() => _HandwritingCanvasState();
}

class _HandwritingCanvasState extends State<HandwritingCanvas> {
  Color _currentColor = Colors.black;
  double _strokeWidth = 2.0;
  String _currentTool = 'pen';
  final List<List<Offset>> _strokes = [];
  List<Offset> _currentStroke = [];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Toolbar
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
          child: Row(
            children: [
              _ToolButton(
                icon: Icons.edit,
                label: 'Pen',
                isSelected: _currentTool == 'pen',
                onTap: () => setState(() {
                  _currentTool = 'pen';
                  _strokeWidth = 2.0;
                }),
              ),
              const SizedBox(width: 4),
              _ToolButton(
                icon: Icons.edit_note,
                label: 'Pencil',
                isSelected: _currentTool == 'pencil',
                onTap: () => setState(() {
                  _currentTool = 'pencil';
                  _strokeWidth = 1.0;
                }),
              ),
              const SizedBox(width: 4),
              _ToolButton(
                icon: Icons.highlight,
                label: 'Marker',
                isSelected: _currentTool == 'marker',
                onTap: () => setState(() {
                  _currentTool = 'marker';
                  _strokeWidth = 6.0;
                }),
              ),
              const SizedBox(width: 4),
              _ToolButton(
                icon: Icons.auto_fix_high,
                label: 'Highlighter',
                isSelected: _currentTool == 'highlighter',
                onTap: () => setState(() {
                  _currentTool = 'highlighter';
                  _strokeWidth = 12.0;
                }),
              ),
              const SizedBox(width: 8),
              Container(
                width: 1,
                height: 24,
                color: isDark ? Colors.white12 : Colors.black12,
              ),
              const SizedBox(width: 8),
              _ToolButton(
                icon: Icons.auto_fix_high,
                label: 'Eraser',
                isSelected: _currentTool == 'eraser',
                onTap: () => setState(() {
                  _currentTool = 'eraser';
                }),
              ),
              const Spacer(),
              // Color picker
              GestureDetector(
                onTap: () => _showColorPicker(),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: _currentColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white24 : Colors.black12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Canvas
        Expanded(
          child: GestureDetector(
            onPanStart: (details) {
              setState(() {
                _currentStroke = [details.localPosition];
              });
            },
            onPanUpdate: (details) {
              setState(() {
                _currentStroke.add(details.localPosition);
              });
            },
            onPanEnd: (details) {
              setState(() {
                _strokes.add(List.from(_currentStroke));
                _currentStroke = [];
              });
            },
            child: Container(
              color: isDark
                  ? const Color(0xFF1A1A2E)
                  : const Color(0xFFFEFEFE),
              child: CustomPaint(
                painter: _HandwritingPainter(
                  strokes: _strokes,
                  currentStroke: _currentStroke,
                  color: _currentColor,
                  strokeWidth: _strokeWidth,
                  tool: _currentTool,
                ),
                size: Size.infinite,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showColorPicker() {
    final colors = [
      Colors.black,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
    ];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Choose Color'),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: colors.map((c) {
            return GestureDetector(
              onTap: () {
                setState(() => _currentColor = c);
                Navigator.pop(ctx);
              },
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _currentColor == c
                        ? Colors.white
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
              : Colors.transparent,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : null,
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 9,
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HandwritingPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final List<Offset> currentStroke;
  final Color color;
  final double strokeWidth;
  final String tool;

  _HandwritingPainter({
    required this.strokes,
    required this.currentStroke,
    required this.color,
    required this.strokeWidth,
    required this.tool,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = tool == 'eraser' ? Colors.transparent : color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (tool == 'highlighter') {
      paint.color = color.withOpacity(0.3);
    }

    for (final stroke in strokes) {
      _drawStroke(canvas, stroke, paint);
    }

    if (currentStroke.isNotEmpty) {
      _drawStroke(canvas, currentStroke, paint);
    }
  }

  void _drawStroke(Canvas canvas, List<Offset> points, Paint paint) {
    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HandwritingPainter oldDelegate) {
    return oldDelegate.strokes != strokes ||
        oldDelegate.currentStroke != currentStroke ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
