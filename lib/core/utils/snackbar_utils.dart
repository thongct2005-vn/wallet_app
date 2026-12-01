import 'package:app/core/services/connectivity_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum SnackbarType { success, failure, info, developing }

class SnackbarUtils {
  SnackbarUtils._();

  static String? _activeKey;
  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason>?
      _activeController;

  static void success(BuildContext context, String message, {String? title}) {
    _show(
      context,
      title: title ?? 'Thành công',
      message: message,
      type: SnackbarType.success,
    );
  }

  static void failure(BuildContext context, String message, {String? title}) {
    _show(
      context,
      title: title ?? 'Thất bại',
      message: message,
      type: SnackbarType.failure,
    );
  }

  static void info(BuildContext context, String message, {String? title}) {
    _show(
      context,
      title: title ?? 'Thông báo',
      message: message,
      type: SnackbarType.info,
    );
  }

  static void developing(
    BuildContext context, {
    String message = 'Tính năng đang phát triển',
    String? title,
  }) {
    _show(
      context,
      title: title ?? 'Thông báo',
      message: message,
      type: SnackbarType.developing,
      duration: const Duration(seconds: 3),
    );
  }

  static void _show(
    BuildContext context, {
    required String title,
    required String message,
    required SnackbarType type,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final key = '${type.name}|$title|$message';
    if (_activeKey == key && _activeController != null) {
      return;
    }

    final config = _configFor(type);

    messenger.clearSnackBars();
    _activeKey = key;
    late final ScaffoldFeatureController<SnackBar, SnackBarClosedReason>
        controller;
    final double bottomMargin =
        ConnectivityService.instance.isBannerVisible ? 74 : 14;

    controller = messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: config.background,
        elevation: 6,
        margin: EdgeInsets.fromLTRB(16, 12, 16, bottomMargin),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: config.accent.withValues(alpha: 0.28),
            width: 1,
          ),
        ),
        duration: duration,
        content: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: config.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(config.icon, color: config.foreground, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.beVietnamPro(
                      color: config.foreground,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: GoogleFonts.beVietnamPro(
                      color: config.foreground.withValues(alpha: 0.88),
                      fontSize: 13,
                      height: 1.38,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    _activeController = controller;
    controller.closed.whenComplete(() {
      if (_activeController == controller) {
        _activeController = null;
        _activeKey = null;
      }
    });
  }

  static _SnackConfig _configFor(SnackbarType type) {
    switch (type) {
      case SnackbarType.success:
        return const _SnackConfig(
          background: AppColors.successBg,
          foreground: Color(0xFF156E3B),
          accent: AppColors.success,
          icon: Icons.check_circle_rounded,
        );
      case SnackbarType.failure:
        return const _SnackConfig(
          background: AppColors.errorBg,
          foreground: Color(0xFFB42318),
          accent: AppColors.error,
          icon: Icons.cancel_rounded,
        );
      case SnackbarType.info:
        return const _SnackConfig(
          background: AppColors.infoBg,
          foreground: Color(0xFF1D4ED8),
          accent: AppColors.info,
          icon: Icons.info_rounded,
        );
      case SnackbarType.developing:
        return const _SnackConfig(
          background: AppColors.primaryTint,
          foreground: AppColors.primaryDark,
          accent: AppColors.primary,
          icon: Icons.rocket_launch_rounded,
        );
    }
  }
}

class _SnackConfig {
  final Color background;
  final Color foreground;
  final Color accent;
  final IconData icon;

  const _SnackConfig({
    required this.background,
    required this.foreground,
    required this.accent,
    required this.icon,
  });
}
