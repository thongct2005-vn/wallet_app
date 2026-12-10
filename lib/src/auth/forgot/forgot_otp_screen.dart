import 'dart:async';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/utils/dialog_utils.dart';
import 'package:app/core/utils/snackbar_utils.dart';
import 'package:app/src/auth/auth_ui.dart';
import 'package:app/src/auth/forgot/forgot_new_secret_screen.dart';
import 'package:app/src/auth/forgot/forgot_type.dart';
import 'package:app/src/auth/login/login_phone_screen.dart';
import 'package:app/src/kyc/kyc_face.screen.dart';
import 'package:app/src/services/auth_service.dart';
import 'package:app/src/services/forgot_service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

const int _resendSeconds = 60;

class ForgotOtpScreen extends StatefulWidget {
  final ForgotType type;
  final String phone;
  final String otpToken;
  final String maskedEmail;
  final bool isTotpRecover;

  const ForgotOtpScreen({
    super.key,
    this.type = ForgotType.password,
    required this.phone,
    required this.otpToken,
    required this.maskedEmail,
    this.isTotpRecover = false,
  });

  @override
  State<ForgotOtpScreen> createState() => _ForgotOtpScreenState();
}

class _ForgotOtpScreenState extends State<ForgotOtpScreen>
    with SmoothAutoFocusMixin {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final ForgotService _forgotService = ForgotService();
  final AuthService _authService = AuthService();

  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isResendingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<int> _countdownNotifier = ValueNotifier<int>(0);
  final ValueNotifier<String> _msgNotifier = ValueNotifier<String>('');
  final ValueNotifier<bool> _hasFocusNotifier = ValueNotifier<bool>(false);
  Timer? _timer;

  @override
  FocusNode get initialFocusNode => _otpFocusNode;

  @override
  void initState() {
    super.initState();
    _otpFocusNode.addListener(_onFocusChanged);
    _startCountdown();
  }

  void _onFocusChanged() {
    _hasFocusNotifier.value = _otpFocusNode.hasFocus;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpFocusNode.removeListener(_onFocusChanged);
    _otpController.dispose();
    _otpFocusNode.dispose();
    _scrollController.dispose();
    _isLoadingNotifier.dispose();
    _isResendingNotifier.dispose();
    _countdownNotifier.dispose();
    _msgNotifier.dispose();
    _hasFocusNotifier.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _countdownNotifier.value = _resendSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_countdownNotifier.value > 0) {
        _countdownNotifier.value = _countdownNotifier.value - 1;
      } else {
        t.cancel();
      }
    });
  }

  void _backToLogin(String message) {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginPhoneScreen(isForceLogout: true, msg: message),
      ),
      (r) => false,
    );
  }

  Future<void> _resend() async {
    _isResendingNotifier.value = true;
    _msgNotifier.value = '';

    final result = widget.isTotpRecover
        ? await _authService.resendTotpRecoverOtp(widget.otpToken)
        : await _forgotService.resendOtp(widget.otpToken);
    if (!mounted) return;
    _isResendingNotifier.value = false;

    if (result['is_success'] == true) {
      _startCountdown();
      SnackbarUtils.success(context, 'Đã gửi lại mã OTP');
    } else if (result['status_code'] == 401) {
      _backToLogin(result['message'] ?? 'Phiên xác thực đã hết hạn');
    } else {
      _msgNotifier.value =
          result['message']?.toString() ?? 'Không thể gửi lại mã';
    }
  }

  Future<void> _verify() async {
    if (_isLoadingNotifier.value) return;
    final code = _otpController.text.trim();
    if (code.length != 6) {
      _msgNotifier.value = 'Vui lòng nhập đủ 6 số';
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    _isLoadingNotifier.value = true;
    _msgNotifier.value = '';

    final result = widget.isTotpRecover
        ? await _authService.verifyTotpRecoverOtp(
            otpToken: widget.otpToken,
            otp: code,
          )
        : await _forgotService.verifyOtp(
            otpToken: widget.otpToken,
            otp: code,
          );
    if (!mounted) return;
    _isLoadingNotifier.value = false;

    if (result['is_success'] != true) {
      if (result['status_code'] == 401) {
        _backToLogin(result['message'] ?? 'Phiên xác thực đã hết hạn');
        return;
      }
      _otpController.clear();
      _msgNotifier.value =
          result['message']?.toString() ?? 'Mã OTP không chính xác';
      requestKeyboardFocus(_otpFocusNode);
      return;
    }

    if (widget.isTotpRecover) {
      if (result['disabled'] == true) {
        await DialogUtils.showNotification(
          context,
          title: 'Đã tắt Google Authenticator',
          message:
              'Google Authenticator đã được gỡ khỏi tài khoản. Vui lòng đăng nhập lại bằng mã OTP gửi qua email.',
          closeText: 'Đăng nhập lại',
        );
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => LoginPhoneScreen(initialPhoneNumber: widget.phone),
          ),
          (r) => false,
        );
        return;
      }

      var confirmed = false;
      await DialogUtils.showConfirmation(
        context,
        title: 'Xác thực khuôn mặt',
        message:
            'Vui lòng xác thực khuôn mặt khớp với hồ sơ đã định danh để tắt Google Authenticator.',
        cancelText: 'Hủy',
        confirmText: 'Tiếp tục',
        onConfirm: () => confirmed = true,
      );
      if (!mounted) return;
      if (!confirmed) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => KycFaceScreen(
            totpRecover: TotpRecoverFaceArgs(
              faceToken: result['face_token'],
              phone: widget.phone,
            ),
          ),
        ),
      );
      return;
    }

    final hasKyc = result['has_kyc'] == true;
    final resetToken = result['reset_token']?.toString();
    if (!hasKyc && resetToken != null && resetToken.isNotEmpty) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => ForgotNewSecretScreen(
            type: widget.type,
            resetToken: resetToken,
            phone: widget.phone,
          ),
        ),
        (r) => r.isFirst,
      );
      return;
    }

    var confirmed = false;
    await DialogUtils.showConfirmation(
      context,
      title: 'Xác thực khuôn mặt',
      message:
          'Vui lòng xác thực khuôn mặt khớp với hồ sơ đã định danh để tiếp tục đặt lại ${widget.type.label}.',
      cancelText: 'Hủy',
      confirmText: 'Tiếp tục',
      onConfirm: () => confirmed = true,
    );
    if (!mounted) return;
    if (!confirmed) {
      if (Navigator.canPop(context)) Navigator.pop(context);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KycFaceScreen(
          forgot: ForgotKycArgs(
            type: widget.type,
            kycToken: result['kyc_token'],
            phone: widget.phone,
            hasKyc: hasKyc,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      appBarTitle: 'Xác nhận OTP',
      onBack: () => Navigator.pop(context),
      scrollController: _scrollController,
      hasFocusListenable: _hasFocusNotifier,
      bottomBar: ValueListenableBuilder<bool>(
        valueListenable: _isLoadingNotifier,
        builder: (context, isLoading, _) {
          return AuthPrimaryButton(
            label: 'Xác nhận',
            loading: isLoading,
            onTap: _verify,
          );
        },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 6),
          AuthHeroBanner(
            icon: IconsaxPlusBold.password_check,
            badgeIcon: IconsaxPlusBold.shield_tick,
            badgeText: widget.isTotpRecover
                ? 'Khôi phục Google Authenticator'
                : 'Khôi phục ${widget.type.label}',
            title: 'Nhập mã xác thực OTP',
            subtitle:
                'Mã xác thực gồm 6 chữ số đã được gửi đến email ${widget.maskedEmail}',
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
            decoration: authCardDeco(radius: 22),
            child: Column(
              children: [
                ValueListenableBuilder<String>(
                  valueListenable: _msgNotifier,
                  builder: (context, msg, _) {
                    return Column(
                      children: [
                        AuthOtpInputRow(
                          controller: _otpController,
                          focusNode: _otpFocusNode,
                          hasError: msg.isNotEmpty,
                          onChanged: (_) {
                            if (_msgNotifier.value.isNotEmpty) {
                              _msgNotifier.value = '';
                            }
                          },
                          onCompleted: (_) => _verify(),
                        ),
                        if (msg.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          AuthErrorBanner(message: msg),
                        ],
                      ],
                    );
                  },
                ),
                const SizedBox(height: 18),
                ValueListenableBuilder<bool>(
                  valueListenable: _isResendingNotifier,
                  builder: (context, isResending, _) {
                    if (isResending) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 6),
                        child: SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: kAuthPink,
                          ),
                        ),
                      );
                    }
                    return ValueListenableBuilder<int>(
                      valueListenable: _countdownNotifier,
                      builder: (context, seconds, _) {
                        final canResend = seconds <= 0;
                        return TextButton.icon(
                          onPressed: canResend ? _resend : null,
                          style: TextButton.styleFrom(
                            foregroundColor: kAuthPinkDark,
                            disabledForegroundColor: kAuthMuted,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          icon: Icon(
                            IconsaxPlusLinear.refresh,
                            size: 16,
                            color: canResend ? kAuthPinkDark : kAuthMuted,
                          ),
                          label: Text(
                            canResend
                                ? 'Gửi lại mã OTP'
                                : 'Gửi lại mã sau ${seconds}s',
                            style: GoogleFonts.beVietnamPro(
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                              fontFeatures: AppTypography.tabularFigures,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
