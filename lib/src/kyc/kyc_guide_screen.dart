import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/utils/dialog_utils.dart';
import 'package:app/src/auth/forgot/forgot_type.dart';
import 'package:app/src/auth/login/login_phone_screen.dart';
import 'package:app/src/home/home_screen.dart';
import 'package:app/src/kyc/kyc_front_id_screen.dart';
import 'package:app/src/kyc/kyc_ui.dart';
import 'package:app/src/services/auth_service.dart';
import 'package:app/src/services/socket_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class KycGuideScreen extends StatelessWidget {
  final ForgotKycArgs? forgot;
  final bool isUpdate;

  const KycGuideScreen({
    super.key,
    this.forgot,
    this.isUpdate = false,
  });

  Future<void> _showConfirmLogout(BuildContext context) async {
    final isSuccess = await DialogUtils.showConfirmationAsync(
      context,
      title: 'Xác nhận',
      message: 'Bạn có chắc chắn muốn đăng xuất không?',
      cancelText: 'Đóng',
      confirmText: 'Đồng ý',
      errorMessage: 'Có lỗi khi đăng xuất. Vui lòng thử lại',
      onConfirm: () async {
        final result = await AuthService().logout();
        SocketService().disconnect();
        await const FlutterSecureStorage().deleteAll();
        return result['is_success'] == true;
      },
    );

    if (isSuccess == true && context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPhoneScreen()),
        (routes) => false,
      );
    }
  }

  void _onContinue(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KycFrontIdScreen(
          forgot: forgot,
          isUpdate: isUpdate,
        ),
      ),
    );
  }

  void _goBack(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else if (isUpdate) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (r) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final showBackButton = forgot != null || isUpdate;
    final canPop = Navigator.canPop(context);

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && isUpdate) _goBack(context);
      },
      child: Scaffold(
      backgroundColor: kKycBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leadingWidth: 60,
        leading: showBackButton
            ? KycCircleButton(
                icon: Icons.arrow_back_ios_new_rounded,
                padding: const EdgeInsets.fromLTRB(16, 6, 0, 6),
                onPressed: () => _goBack(context),
              )
            : null,
        title: Text(
          isUpdate ? 'Cập nhật danh tính' : 'Xác thực danh tính',
          style: AppTypography.appBarTitle,
        ),
        actions: [
          if (!showBackButton)
            KycCircleButton(
              tooltip: 'Đăng xuất',
              icon: IconsaxPlusLinear.logout,
              iconColor: kKycPinkDark,
              padding: const EdgeInsets.fromLTRB(0, 6, 16, 6),
              onPressed: () => _showConfirmLogout(context),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isUpdate
                          ? 'Cập nhật giấy tờ tùy thân'
                          : 'Hoàn tất định danh trong 1 phút',
                      style: AppTypography.heading,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Chuẩn bị CCCD/CMND bản gốc còn hiệu lực và thực hiện theo 3 bước dưới đây.',
                      style: AppTypography.subtitle,
                    ),
                    const SizedBox(height: 20),

                    // 3 bước thực hiện — chỉ dùng số thứ tự, gọn và rõ ràng
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
                      decoration: kycCardDeco(radius: AppRadius.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStepRow(
                            number: '1',
                            title: 'Chụp mặt trước CCCD / CMND',
                            description:
                                'Đặt giấy tờ vừa khung, rõ ảnh chân dung và số định danh.',
                            isLast: false,
                          ),
                          _buildStepRow(
                            number: '2',
                            title: 'Chụp mặt sau CCCD / CMND',
                            description:
                                'Rõ vùng chip điện tử, mã MRZ và ngày cấp.',
                            isLast: false,
                          ),
                          _buildStepRow(
                            number: '3',
                            title: 'Xác thực khuôn mặt',
                            description:
                                'Đưa khuôn mặt vào khung oval và giữ yên 3 giây.',
                            isLast: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Lưu ý gọn, không dùng icon thừa
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lưu ý khi chụp',
                            style: GoogleFonts.beVietnamPro(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: kKycText,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildNoteItem(
                            'Dùng bản gốc chính chủ, không chụp lại qua màn hình hay bản photocopy.',
                          ),
                          _buildNoteItem(
                            'Chọn nơi đủ ánh sáng, tránh lóa đèn hoặc che mất góc thẻ.',
                          ),
                          _buildNoteItem(
                            'Tháo kính râm, khẩu trang và mũ khi quét khuôn mặt.',
                            isLast: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Thông tin định danh được mã hóa và bảo mật theo tiêu chuẩn của Ví LumaPay.',
                        style: AppTypography.caption,
                      ),
                    ),
                  ],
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
                label: 'Bắt đầu xác thực',
                onTap: () => _onContinue(context),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildStepRow({
    required String number,
    required String title,
    required String description,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  number,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kKycPinkDark,
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1.5,
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    color: AppColors.borderSubtle,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 14 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: kKycText,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(description, style: AppTypography.bodyMuted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteItem(String text, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(top: 7, right: 10),
            decoration: const BoxDecoration(
              color: kKycPink,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.beVietnamPro(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
