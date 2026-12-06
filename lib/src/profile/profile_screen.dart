import 'package:app/core/controller/user_controller.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/utils/dialog_utils.dart';
import 'package:app/core/utils/snackbar_utils.dart';
import 'package:app/core/widgets/app_icon_badge.dart';
import 'package:app/src/auth/login/login_phone_screen.dart';
import 'package:app/src/kyc/kyc_guide_screen.dart';
import 'package:app/src/link_bank/manage_linked_banks_screen.dart';
import 'package:app/src/profile/security_screen.dart';
import 'package:app/src/profile/transaction_limits_screen.dart';
import 'package:app/src/support/ai_support_chat_screen.dart';
import 'package:app/src/services/auth_service.dart';
import 'package:app/src/services/socket_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final UserController _userController = Get.find<UserController>();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return ColoredBox(
      color: AppColors.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 36),
        child: Column(
          children: [
            _buildHeader(context, top),
            const SizedBox(height: 14),
            Obx(
              () => Text(
                _userController.fullName.value,
                textAlign: TextAlign.center,
                style: GoogleFonts.beVietnamPro(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.borderSubtle),
                boxShadow: AppShadows.cardSubtle,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    IconsaxPlusBold.call,
                    color: AppColors.primaryDark,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Obx(
                    () => Text(
                      _userController.phone.value,
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 14.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _buildSectionLabel('Tài khoản'),
            _buildGroup([
              _buildItem(
                context,
                icon: IconsaxPlusBold.personalcard,
                highlight: const Color(0xFF818CF8),
                accent: const Color(0xFF4F46E5),
                title: 'Thông tin cá nhân',
                description: 'Cập nhật thông tin cá nhân của bạn',
                onTap: () => _showConfirmUpdateKyc(context),
              ),
              _buildItem(
                context,
                icon: IconsaxPlusBold.shield_tick,
                highlight: const Color(0xFFA78BFA),
                accent: const Color(0xFF6D28D9),
                title: 'Bảo mật',
                description: 'Mật khẩu, PIN, vân tay',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SecurityScreen(),
                    ),
                  );
                },
              ),
              _buildItem(
                context,
                icon: IconsaxPlusBold.bank,
                highlight: const Color(0xFF38BDF8),
                accent: const Color(0xFF0284C7),
                title: 'Ngân hàng liên kết',
                description: 'Quản lý các ngân hàng liên kết với ví',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageLinkedBanksScreen(),
                    ),
                  );
                },
              ),
              _buildItem(
                context,
                icon: IconsaxPlusBold.status_up,
                highlight: const Color(0xFF34D399),
                accent: const Color(0xFF059669),
                title: 'Hạn mức',
                description: 'Xem hạn mức và sức chứa của ví',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const TransactionLimitsScreen(),
                    ),
                  );
                },
              ),
            ]),
            const SizedBox(height: 18),
            _buildSectionLabel('Chung'),
            _buildGroup([
              _buildItem(
                context,
                icon: IconsaxPlusBold.notification_bing,
                highlight: const Color(0xFFFBBF24),
                accent: const Color(0xFFD97706),
                title: 'Thông báo',
                description: 'Quản lý các thông báo và cập nhật',
                onTap: () => SnackbarUtils.developing(context),
              ),
              _buildItem(
                context,
                icon: IconsaxPlusBold.headphone,
                highlight: const Color(0xFFF472B6),
                accent: const Color(0xFFDB2777),
                title: 'Hỗ trợ',
                description: 'Chat với Trợ lý AI tư vấn 24/7',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AiSupportChatScreen(),
                    ),
                  );
                },
              ),
            ]),
            const SizedBox(height: 18),
            _buildGroup([
              _buildItem(
                context,
                icon: IconsaxPlusBold.logout_1,
                highlight: const Color(0xFFF87171),
                accent: AppColors.error,
                title: 'Đăng xuất',
                description: 'Đăng xuất khỏi tài khoản',
                onTap: () => _showConfirmLogout(context),
                titleColor: AppColors.error,
                showChevron: false,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, double top) {
    return SizedBox(
      height: 170 + top,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipPath(
            clipper: CurvedHeaderClipper(),
            child: Container(
              height: 150 + top,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: AppColors.heroCardGradient,
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -30,
                    top: -30,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  Positioned(
                    left: -40,
                    bottom: 10,
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 60 + top,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 106,
                height: 106,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.28),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(5),
                child: ClipOval(
                  child: Image.asset(
                    'assets/default_avatar.png',
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 96,
                      height: 96,
                      color: AppColors.primarySoft,
                      child: const Icon(
                        IconsaxPlusBold.user,
                        color: AppColors.primaryDark,
                        size: 38,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 20, 8),
        child: Text(
          label.toUpperCase(),
          style: GoogleFonts.beVietnamPro(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }

  Widget _buildGroup(List<Widget> items) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      children.add(items[i]);
      if (i != items.length - 1) {
        children.add(
          const Padding(
            padding: EdgeInsets.only(left: 72, right: 16),
            child: Divider(height: 1, thickness: 1, color: AppColors.divider),
          ),
        );
      }
    }
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: AppDecorations.card(radius: AppRadius.lg),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Material(
          color: AppColors.surface,
          child: Column(children: children),
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context, {
    required IconData icon,
    required Color highlight,
    required Color accent,
    required String title,
    required String description,
    required VoidCallback? onTap,
    Color? titleColor,
    bool showChevron = true,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            AppIconBadge(
              icon: icon,
              highlight: highlight,
              accent: accent,
              size: 46,
              iconSize: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            if (showChevron)
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceSubtle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                  size: 18,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showConfirmUpdateKyc(BuildContext context) {
    DialogUtils.showConfirmation(
      context,
      title: 'Cập nhật thông tin',
      message: 'Bạn có muốn cập nhật thông tin cá nhân không?',
      cancelText: 'Không',
      confirmText: 'Có',
      onConfirm: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const KycGuideScreen(isUpdate: true),
          ),
        );
      },
    );
  }

  Future<void> _showConfirmLogout(BuildContext context) async {
    final isSuccess = await DialogUtils.showConfirmationAsync(
      context,
      title: 'Xác nhận',
      message: 'Bạn có chắc chắn muốn đăng xuất',
      cancelText: 'Đóng',
      confirmText: 'Đồng ý',
      errorMessage: 'Có lỗi khi đăng xuất. Vui lòng thử lại',
      onConfirm: () => _logout(),
    );

    if (isSuccess == true && context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPhoneScreen()),
        (routes) => false,
      );
    }
  }

  Future<bool> _logout() async {
    final result = await _authService.logout();
    SocketService().disconnect();
    await _storage.deleteAll();
    return result['is_success'] == true;
  }
}

class CurvedHeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 50,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) {
    return false;
  }
}
