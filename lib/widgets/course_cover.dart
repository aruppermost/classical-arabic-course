import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import 'arabic.dart';

/// A course's cover art: its colours, a geometric star pattern and its
/// Arabic title in large calligraphic type.
class CourseCover extends StatelessWidget {
  const CourseCover({
    super.key,
    required this.course,
    this.height = 150,
    this.titleSize = 34,
    this.radius = 16,
  });

  final Course course;
  final double? height;
  final double titleSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c1 = Color(course.colors.first), c2 = Color(course.colors.last);
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: Radius.circular(radius)),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [c1, c2],
                ),
              ),
            ),
            CustomPaint(painter: _StarPattern()),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    course.titleAr,
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: kMatnFont,
                      fontSize: titleSize,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.9,
                      shadows: const [
                        Shadow(color: Colors.black26, blurRadius: 12),
                      ],
                    ),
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

/// Faint eight-pointed stars, a motif from Islamic geometric art.
class _StarPattern extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const step = 46.0;
    for (var y = 0.0; y < size.height + step; y += step) {
      for (var x = 0.0; x < size.width + step; x += step) {
        final o = Offset(x + ((y ~/ step).isOdd ? step / 2 : 0), y);
        for (final turn in [0.0, pi / 4]) {
          final path = Path();
          for (var i = 0; i < 4; i++) {
            final a = turn + i * pi / 2;
            final p = o + Offset(cos(a), sin(a)) * 14;
            i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
          }
          canvas.drawPath(path..close(), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A small rounded label, such as a track or a level.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color, this.textColor, this.icon});

  final String text;
  final Color? color;
  final Color? textColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = textColor ?? scheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color ?? scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
