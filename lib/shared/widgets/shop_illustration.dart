import 'package:flutter/material.dart';
import 'package:suken_beje/core/theme/app_colors.dart';

/// Tasteful, lightweight modern shop illustration for the login screen.
class ShopIllustration extends StatelessWidget {
  const ShopIllustration({super.key, this.height = 108});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        size: Size(height * 1.9, height),
        painter: _ShopIllustrationPainter(),
      ),
    );
  }
}

class _ShopIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final baseY = size.height * 0.88;

    // Soft lavender backdrop blob
    final bgPaint = Paint()..color = AppColors.surfaceLightPurple;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, size.height * 0.52),
          width: size.width * 0.86,
          height: size.height * 0.78,
        ),
        const Radius.circular(28),
      ),
      bgPaint,
    );

    // Subtle ground line
    final groundPaint = Paint()
      ..color = AppColors.surfaceSubtlePurple
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centerX - size.width * 0.34, baseY),
      Offset(centerX + size.width * 0.34, baseY),
      groundPaint,
    );

    // Shop building body
    final shopRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        centerX - 44,
        baseY - 56,
        88,
        56,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(shopRect, Paint()..color = Colors.white);
    canvas.drawRRect(
      shopRect,
      Paint()
        ..color = AppColors.borderLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Storefront window & door
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - 34, baseY - 36, 36, 24),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors.surfaceLightPurple,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX + 10, baseY - 36, 22, 36),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors.primaryPurple.withValues(alpha: 0.16),
    );

    // Purple awning
    final awningRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(centerX - 50, baseY - 70, 100, 18),
      const Radius.circular(8),
    );
    canvas.drawRRect(awningRect, Paint()..color = AppColors.primaryPurple);

    // Awning stripes
    final stripePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28);
    for (var i = -2; i <= 2; i += 2) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(centerX + i * 16 - 5, baseY - 70, 10, 18),
          const Radius.circular(4),
        ),
        stripePaint,
      );
    }

    // Floating analytics/receipt badge on right
    final badgeRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(centerX + 52, baseY - 62, 36, 30),
      const Radius.circular(8),
    );
    canvas.drawRRect(badgeRect, Paint()..color = Colors.white);
    canvas.drawRRect(
      badgeRect,
      Paint()
        ..color = AppColors.primaryPurple.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // Mini bar chart inside badge
    final barPaint = Paint()
      ..color = AppColors.positiveGreen
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centerX + 61, baseY - 39),
      Offset(centerX + 61, baseY - 46),
      barPaint,
    );
    canvas.drawLine(
      Offset(centerX + 70, baseY - 39),
      Offset(centerX + 70, baseY - 52),
      barPaint,
    );
    canvas.drawLine(
      Offset(centerX + 79, baseY - 39),
      Offset(centerX + 79, baseY - 49),
      barPaint,
    );

    // Floating coin/ETB dot on left (Champagne Gold accent)
    canvas.drawCircle(
      Offset(centerX - 66, baseY - 46),
      11,
      Paint()..color = AppColors.surfaceChampagne,
    );
    canvas.drawCircle(
      Offset(centerX - 66, baseY - 46),
      5,
      Paint()..color = AppColors.champagneGold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
