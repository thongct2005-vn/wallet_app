import 'package:app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class CircleBackButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;

  const CircleBackButton({
    super.key,
    required this.onPressed,
    this.icon = Icons.arrow_back_ios_new_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderSubtle),
        shape: BoxShape.circle,
        color: AppColors.surface.withValues(alpha: 0.94),
        boxShadow: AppShadows.floatingControl,
      ),
      child: IconButton(
        tooltip: 'Quay lại',
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
        icon: Icon(icon, size: 17, color: AppColors.textPrimary),
      ),
    );
  }
}
