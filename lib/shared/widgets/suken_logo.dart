import 'package:flutter/material.dart';
import 'package:suken_beje/core/theme/app_colors.dart';

/// Branded Suken Beje shop emblem widget.
class SukenLogo extends StatelessWidget {
  const SukenLogo({
    super.key,
    this.size = 76,
    this.inverted = false,
  });

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: inverted ? null : AppColors.brandGradient,
        color: inverted ? Colors.white : null,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: (inverted ? Colors.black : AppColors.primaryPurple)
                .withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.storefront_rounded,
            size: size * 0.54,
            color: inverted ? AppColors.primaryPurple : Colors.white,
          ),
          Positioned(
            bottom: size * 0.14,
            right: size * 0.14,
            child: Container(
              padding: EdgeInsets.all(size * 0.04),
              decoration: BoxDecoration(
                color: inverted ? AppColors.primaryPurple : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: size * 0.18,
                color: inverted ? Colors.white : AppColors.primaryPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
