import 'package:app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Biểu tượng duotone (nền pastel bo góc + icon Bold tô gradient bằng ShaderMask)
/// dùng thống nhất cho Tác vụ nhanh, Tiện ích ở Home, Profile, Auth và KYC.
class AppIconBadge extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final Color highlight;
  final double size;
  final double iconSize;

  const AppIconBadge({
    super.key,
    required this.icon,
    required this.accent,
    required this.highlight,
    this.size = 48,
    this.iconSize = 23,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.32);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            highlight.withValues(alpha: 0.20),
            accent.withValues(alpha: 0.09),
          ],
        ),
        border: Border.all(
          color: accent.withValues(alpha: 0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned(
              top: -size * 0.24,
              right: -size * 0.22,
              child: Container(
                width: size * 0.62,
                height: size * 0.62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.52),
                ),
              ),
            ),
            Center(
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [highlight, accent],
                ).createShader(bounds),
                child: Icon(icon, size: iconSize, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Huy hiệu tròn nhiều lớp cho đầu trang Auth & KYC, hỗ trợ huy hiệu phụ góc dưới phải.
class AppHeroIcon extends StatelessWidget {
  final IconData icon;
  final IconData? badgeIcon;
  final Color badgeColor;
  final double size;
  final double iconSize;
  final List<Color> gradientColors;

  const AppHeroIcon({
    super.key,
    required this.icon,
    this.badgeIcon,
    this.badgeColor = AppColors.success,
    this.size = 76,
    this.iconSize = 30,
    this.gradientColors = const [Color(0xFFF45B93), AppColors.primaryDark],
  });

  @override
  Widget build(BuildContext context) {
    final shadowColor = gradientColors.last;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(
              color: shadowColor.withValues(alpha: 0.14),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: shadowColor.withValues(alpha: 0.20),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipOval(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -size * 0.22,
                    right: -size * 0.18,
                    child: Container(
                      width: size * 0.56,
                      height: size * 0.56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                  ),
                  Center(
                    child: Icon(icon, color: Colors.white, size: iconSize),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (badgeIcon != null)
          Positioned(
            right: -2,
            bottom: -2,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderSubtle),
                boxShadow: AppShadows.floatingControl,
              ),
              child: Center(
                child: Icon(badgeIcon, size: 16, color: badgeColor),
              ),
            ),
          ),
      ],
    );
  }
}
