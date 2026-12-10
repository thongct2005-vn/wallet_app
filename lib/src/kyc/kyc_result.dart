import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/app_icon_badge.dart';
import 'package:app/src/auth/forgot/forgot_type.dart';
import 'package:app/src/home/home_screen.dart';
import 'package:app/src/kyc/kyc_face.screen.dart';
import 'package:app/src/kyc/kyc_guide_screen.dart';
import 'package:app/src/kyc/kyc_ui.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class KycResultScreen extends StatelessWidget {
  final bool isSuccess;
  final String msg;
  final ForgotKycArgs? forgot;
  final TotpRecoverFaceArgs? totpRecover;
  final bool isUpdate;

  const KycResultScreen({
    super.key,
    required this.isSuccess,
    required this.msg,
    this.forgot,
    this.totpRecover,
    this.isUpdate = false,
  });

  void _onPrimaryAction(BuildContext context) {
    // Luồng quên mật khẩu/PIN hoặc tắt Google Authenticator: chụp lại khuôn mặt ngay
    if (forgot != null || totpRecover != null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) =>
              KycFaceScreen(forgot: forgot, totpRecover: totpRecover),
        ),
        (r) => r.settings.name == kForgotOtpRoute || r.isFirst,
      );
      return;
    }
    if (isSuccess) {
      if (isUpdate && Navigator.canPop(context)) {
        Navigator.popUntil(context, (r) => r.isFirst);
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (r) => false,
        );
      }
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => KycGuideScreen(isUpdate: isUpdate),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = isSuccess ? kKycSuccess : kKycError;
    final highlightColor = isSuccess
        ? const Color(0xFF34D399)
        : const Color(0xFFF87171);
    final titleText = isUpdate
        ? (isSuccess ? 'Cập nhật thành công' : 'Cập nhật thất bại')
        : (isSuccess ? 'Xác minh thành công' : 'Xác minh thất bại');
    final subtitleText = msg.trim().isNotEmpty
        ? msg
        : (isSuccess
              ? 'Hồ sơ định danh của bạn đã được ghi nhận trên Ví LumaPay.'
              : 'Chưa thể đối chiếu thông tin. Vui lòng kiểm tra lại ảnh chụp và thử lại.');

    return Scaffold(
      backgroundColor: kKycBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text('Kết quả xác thực', style: AppTypography.appBarTitle),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
                    decoration: kycCardDeco(radius: AppRadius.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.78, end: 1.0),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutBack,
                          builder: (context, value, child) =>
                              Transform.scale(scale: value, child: child),
                          child: AppIconBadge(
                            icon: isSuccess
                                ? IconsaxPlusBold.shield_tick
                                : IconsaxPlusBold.shield_cross,
                            highlight: highlightColor,
                            accent: accentColor,
                            size: 72,
                            iconSize: 36,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          titleText,
                          textAlign: TextAlign.center,
                          style: AppTypography.heading.copyWith(
                            color: accentColor,
                            fontSize: 21,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitleText,
                          textAlign: TextAlign.center,
                          style: AppTypography.subtitle,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Divider(height: 1, color: AppColors.divider),
                        ),
                        if (isSuccess)
                          _buildSuccessSummary()
                        else
                          _buildFailureSuggestions(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: KycPrimaryButton(
                label: isSuccess ? 'Về trang chủ' : 'Thực hiện lại',
                onTap: () => _onPrimaryAction(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessSummary() {
    return Column(
      children: [
        _buildSummaryRow(
          label: 'Trạng thái',
          value: 'Đã xác thực eKYC',
          valueColor: kKycSuccess,
        ),
        const SizedBox(height: 12),
        _buildSummaryRow(
          label: 'Tính năng mở khóa',
          value: 'Chuyển tiền, Nạp/Rút & Ngân hàng',
        ),
      ],
    );
  }

  Widget _buildSummaryRow({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.bodyMuted),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.beVietnamPro(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: valueColor ?? kKycText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFailureSuggestions() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gợi ý để xác thực thành công',
            style: GoogleFonts.beVietnamPro(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: kKycText,
            ),
          ),
          const SizedBox(height: 8),
          if (forgot == null && totpRecover == null) ...[
            _buildRetryBullet('Chụp giấy tờ bản gốc rõ nét, đủ 4 góc, không lóa đèn.'),
            const SizedBox(height: 6),
          ],
          _buildRetryBullet('Giữ khuôn mặt ngay ngắn trong khung oval và đủ sáng.'),
        ],
      ),
    );
  }

  Widget _buildRetryBullet(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 5,
          height: 5,
          margin: const EdgeInsets.only(top: 6.5, right: 8),
          decoration: const BoxDecoration(
            color: kKycPink,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.beVietnamPro(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.42,
            ),
          ),
        ),
      ],
    );
  }
}
