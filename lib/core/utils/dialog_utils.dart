import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DialogUtils {
  DialogUtils._();

  static Future<void> showNotification(
    BuildContext context, {
    required String title,
    required String message,
    String closeText = 'Đóng',
    bool barrierDismissible = false,
    VoidCallback? onClose,
  }) {
    var closedHandled = false;
    void invokeOnClose() {
      if (closedHandled) return;
      closedHandled = true;
      onClose?.call();
    }

    return showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => _DialogShell(
        title: title,
        message: message,
        actions: [
          _FilledBrandButton(
            text: closeText,
            onPressed: () {
              Navigator.of(context).pop();
              invokeOnClose();
            },
          ),
        ],
      ),
    ).whenComplete(invokeOnClose);
  }

  static Future<void> showConfirmation(
    BuildContext context, {
    required String title,
    required String message,
    String cancelText = 'Hủy',
    String confirmText = 'Xác nhận',
    VoidCallback? onCancel,
    VoidCallback? onConfirm,
  }) {
    return showDialog(
      context: context,
      builder: (context) => _DialogShell(
        title: title,
        message: message,
        actions: [
          Expanded(
            child: _OutlinedSecondaryButton(
              text: cancelText,
              onPressed: () {
                Navigator.of(context).pop();
                onCancel?.call();
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _FilledBrandButton(
              text: confirmText,
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm?.call();
              },
            ),
          ),
        ],
      ),
    );
  }

  static Future<bool?> showConfirmationAsync(
    BuildContext context, {
    required String title,
    required String message,
    String cancelText = 'Hủy',
    String confirmText = 'Xác nhận',
    required Future<bool> Function() onConfirm,
    String? errorMessage,
  }) {
    bool isLoading = false;
    return showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return _DialogShell(
            title: title,
            message: message,
            actions: [
              Expanded(
                child: _OutlinedSecondaryButton(
                  text: cancelText,
                  onPressed: isLoading
                      ? null
                      : () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FilledBrandButton(
                  text: confirmText,
                  isLoading: isLoading,
                  onPressed: isLoading
                      ? null
                      : () async {
                          setDialogState(() => isLoading = true);
                          final success = await onConfirm();
                          if (!context.mounted) return;

                          if (success) {
                            Navigator.of(context).pop(true);
                          } else {
                            setDialogState(() => isLoading = false);
                            if (errorMessage != null) {
                              SnackbarUtils.failure(context, errorMessage);
                            }
                          }
                        },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DialogShell extends StatelessWidget {
  final String title;
  final String message;
  final List<Widget> actions;

  const _DialogShell({
    required this.title,
    required this.message,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.appBarTitle,
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: actions.length == 1
                    ? [Expanded(child: actions.first)]
                    : actions,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilledBrandButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const _FilledBrandButton({
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final active = !isLoading && onPressed != null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: active ? onPressed : null,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: active ? AppColors.brandGradient : null,
            color: active ? null : AppColors.surfaceDisabled,
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                      strokeWidth: 2.4,
                    ),
                  )
                : Text(
                    text,
                    style: GoogleFonts.beVietnamPro(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                      color: active ? Colors.white : AppColors.textDisabled,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _OutlinedSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const _OutlinedSecondaryButton({
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surfaceSubtle,
          foregroundColor: AppColors.textPrimary,
          disabledForegroundColor: AppColors.textDisabled,
          side: const BorderSide(color: AppColors.border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.beVietnamPro(
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
      ),
    );
  }
}
