import 'package:flutter/material.dart';
import 'package:suken_beje/core/theme/app_colors.dart';

/// Branded Suken Beje shop emblem.
///
/// Automatically displays `assets/images/logo.png` when present, and falls back
/// to the Royal Purple & Champagne Gold storefront emblem otherwise.
class SukenLogo extends StatelessWidget {
  const SukenLogo({
    super.key,
    this.size = 76,
    this.inverted = false,
  });

  final double size;
  final bool inverted;

  static const String logoAssetPath = 'assets/images/logo.png';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted ? Colors.white : AppColors.primaryPurple,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: (inverted ? Colors.black : AppColors.primaryPurple)
                .withValues(alpha: 0.14),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        logoAssetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Padding(
          padding: EdgeInsets.all(size * 0.12),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.storefront_rounded,
                size: size * 0.52,
                color: inverted ? AppColors.primaryPurple : Colors.white,
              ),
              Positioned(
                bottom: size * 0.14,
                right: size * 0.14,
                child: Container(
                  padding: EdgeInsets.all(size * 0.045),
                  decoration: const BoxDecoration(
                    color: AppColors.champagneGold,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: size * 0.16,
                    color: AppColors.textDarkNavy,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
