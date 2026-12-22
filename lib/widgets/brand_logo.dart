import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Custom-painted Thirumani monogram matching the exact SVG mark in the HTML site.
class ThirumaniMark extends StatelessWidget {
  final double size;
  final bool onDark;

  const ThirumaniMark({
    super.key,
    this.size = 40,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ThirumaniMarkPainter(onDark: onDark),
    );
  }
}

class _ThirumaniMarkPainter extends CustomPainter {
  final bool onDark;
  _ThirumaniMarkPainter({required this.onDark});

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 64.0;
    final sy = size.height / 64.0;
    canvas.save();
    canvas.scale(sx, sy);

    // Main stylized "T" path
    final tPath = Path()
      ..moveTo(12, 16)
      ..cubicTo(18, 12, 34, 11, 52, 13)
      ..cubicTo(46, 18, 39, 19, 35, 19)
      ..lineTo(30, 48)
      ..cubicTo(29, 52, 24, 55, 18, 55)
      ..cubicTo(21, 51, 22, 47, 23, 42)
      ..lineTo(27, 19)
      ..cubicTo(21, 19, 16, 21, 12, 25)
      ..cubicTo(10, 21, 10, 18, 12, 16)
      ..close();

    final tPaint = Paint()
      ..color = onDark ? AppColors.white : AppColors.navy
      ..style = PaintingStyle.fill;
    canvas.drawPath(tPath, tPaint);

    // Gold sweeping underline swoosh
    final swooshPath = Path()
      ..moveTo(10, 53)
      ..cubicTo(20, 57, 38, 48, 53, 45)
      ..cubicTo(42, 52, 24, 61, 10, 53)
      ..close();

    final swooshPaint = Paint()
      ..shader = onDark
          ? const LinearGradient(
              colors: [AppColors.goldLight, AppColors.goldLight],
            ).createShader(const Rect.fromLTWH(10, 45, 43, 16))
          : const LinearGradient(
              colors: [
                AppColors.goldDark,
                AppColors.goldLight,
                AppColors.gold,
              ],
            ).createShader(const Rect.fromLTWH(10, 45, 43, 16));
    canvas.drawPath(swooshPath, swooshPaint);

    if (!onDark) {
      final accentPath = Path()
        ..moveTo(15, 20)
        ..cubicTo(22, 17, 36, 16, 48, 16);
      final accentPaint = Paint()
        ..color = AppColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(accentPath, accentPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ThirumaniMarkPainter oldDelegate) =>
      oldDelegate.onDark != onDark;
}

class BrandLogo extends StatelessWidget {
  final String brandName;
  final String brandSub;
  final bool onDark;
  final double markSize;
  final double nameFontSize;
  final VoidCallback? onTap;

  const BrandLogo({
    super.key,
    required this.brandName,
    required this.brandSub,
    this.onDark = false,
    this.markSize = 40,
    this.nameFontSize = 20,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ThirumaniMark(size: markSize, onDark: onDark),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              brandName,
              style: AppTypography.display(
                size: nameFontSize,
                weight: FontWeight.w700,
                color: onDark ? AppColors.white : AppColors.navy,
                letterSpacing: 1.2,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 12, height: 1, color: AppColors.gold),
                const SizedBox(width: 6),
                Text(
                  brandSub,
                  style: AppTypography.body(
                    size: nameFontSize * 0.45,
                    weight: FontWeight.w600,
                    color: onDark ? AppColors.goldLight : AppColors.goldDark,
                    letterSpacing: 2.5,
                    height: 1.0,
                  ),
                ),
                const SizedBox(width: 6),
                Container(width: 12, height: 1, color: AppColors.gold),
              ],
            ),
          ],
        ),
      ],
    );

    if (onTap == null) return child;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: child),
    );
  }
}
