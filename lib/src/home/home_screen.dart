import 'dart:math' as math;

import 'package:app/core/controller/user_controller.dart';
import 'package:app/core/network/api_error_handler.dart';
import 'package:app/core/services/connectivity_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/utils/format_utils.dart';
import 'package:app/core/utils/snackbar_utils.dart';
import 'package:app/core/widgets/app_icon_badge.dart';
import 'package:app/core/widgets/pin_bottomsheet/create_pin_bottom_sheet.dart';
import 'package:app/src/history/history_screen.dart';
import 'package:app/src/postpaid/postpaid_screen.dart';
import 'package:app/src/profile/profile_screen.dart';
import 'package:app/src/promotion/promo_item_card.dart';
import 'package:app/src/promotion/promotion_screen.dart';
import 'package:app/src/qr/qr_main_screen.dart';
import 'package:app/src/services/app_data_service.dart';
import 'package:app/src/services/user_service.dart';
import 'package:app/src/topup_withdraw/topup_withdraw_screen.dart';
import 'package:app/src/transfer/contact_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// Đặt nút QR giữa thanh bottom nhưng hạ thấp xuống, chỉ cao hơn mép trên thanh bottom 10% chiều cao nút.
class _LowCenterDockedFabLocation extends StandardFabLocation
    with FabCenterOffsetX, FabDockedOffsetY {
  const _LowCenterDockedFabLocation({this.protrusionFraction = 0.10});

  final double protrusionFraction;

  @override
  double getOffsetY(
    ScaffoldPrelayoutGeometry scaffoldGeometry,
    double adjustment,
  ) {
    final double baseY = super.getOffsetY(scaffoldGeometry, adjustment);
    if (scaffoldGeometry.minInsets.bottom > 0.0 ||
        scaffoldGeometry.snackBarSize.height > 0.0 ||
        scaffoldGeometry.bottomSheetSize.height > 0.0) {
      return baseY;
    }

    final double fabHeight = scaffoldGeometry.floatingActionButtonSize.height;
    final double loweredY = baseY + fabHeight * (0.5 - protrusionFraction);
    final double maxFabY =
        scaffoldGeometry.scaffoldSize.height -
        fabHeight -
        scaffoldGeometry.minViewPadding.bottom;
    return math.min(maxFabY, loweredY);
  }
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<PromotionItemData> _weeklyWatchMovies = [
    PromotionItemData(
      name: 'Mẹ Mìn',
      imagePath: 'assets/me-min.png',
      discountPercent: 10,
      originalPrice: '100.000đ',
      discountedPrice: '90.000đ',
      rating: '9/10',
      ageRating: '18+',
    ),
    PromotionItemData(
      name: 'Trại Giam Hạnh Phúc',
      imagePath: 'assets/trai-giam-hanh-phuc.png',
      discountPercent: 15,
      originalPrice: '110.000đ',
      discountedPrice: '93.500đ',
      rating: '9.2/10',
      ageRating: '18+',
    ),
    PromotionItemData(
      name: 'Bò Sữa Bay',
      imagePath: 'assets/bo-sua-bay.png',
      discountPercent: 10,
      originalPrice: '100.000đ',
      discountedPrice: '90.000đ',
      rating: '8.9/10',
      ageRating: '16+',
    ),
    PromotionItemData(
      name: 'Ngày Con Còn Mẹ',
      imagePath: 'assets/ngay-con-con-me.png',
      discountPercent: 10,
      originalPrice: '95.000đ',
      discountedPrice: '85.500đ',
      rating: '9.1/10',
      ageRating: '16+',
    ),
  ];

  final UserService _userService = UserService();
  final AppDataService _appDataService = AppDataService();
  final UserController _userController = Get.find<UserController>();
  String _fullName = '';
  bool _isHidenWalletBalance = false;
  bool _hasPin = false;
  int _selectedIndex = 0;

  String get _liveBalance =>
      '${FormatUtils.formatDisplayNumber(num.tryParse(_userController.balance.value) ?? 0)}đ';

  @override
  void initState() {
    super.initState();
    _fullName = _userController.fullName.value;
    _hasPin = _userController.hasPin.value;
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      _buildHomeContent(context),
      const PromotionScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return FreezePinMediaQuery(
      child: PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: AppColors.background,
          extendBodyBehindAppBar: true,
          resizeToAvoidBottomInset: false,
          appBar: _selectedIndex == 0
              ? PreferredSize(
                  preferredSize: const Size.fromHeight(76),
                  child: AppBar(
                    title: _buildAvatar(context),
                    automaticallyImplyLeading: false,
                    toolbarHeight: 76,
                    titleSpacing: 16,
                  ),
                )
              : PreferredSize(
                  preferredSize: const Size.fromHeight(0),
                  child: AppBar(automaticallyImplyLeading: false),
                ),
          body: Stack(
            children: [
              if (_selectedIndex == 0)
                Container(
                  width: double.infinity,
                  height: 360,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: AppColors.headerWashColors,
                      stops: const [0.0, 0.48, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              RepaintBoundary(
                child: IndexedStack(index: _selectedIndex, children: pages),
              ),
            ],
          ),
          floatingActionButton: _buildQrFab(context),
          floatingActionButtonLocation: const _LowCenterDockedFabLocation(
            protrusionFraction: 0.10,
          ),
          bottomNavigationBar: BottomAppBar(
            color: AppColors.surface,
            elevation: 10,
            shadowColor: const Color(0xFF2B1320).withValues(alpha: 0.14),
            surfaceTintColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            shape: const CircularNotchedRectangle(),
            notchMargin: 7.0,
            child: SizedBox(
              height: 62,
              child: Row(
                children: [
                  Expanded(
                    child: _buildNavItem(
                      IconsaxPlusLinear.home_2,
                      IconsaxPlusBold.home_2,
                      'Trang chủ',
                      0,
                    ),
                  ),
                  Expanded(
                    child: _buildNavItem(
                      IconsaxPlusLinear.gift,
                      IconsaxPlusBold.gift,
                      'Ưu đãi',
                      1,
                    ),
                  ),
                  const SizedBox(width: 68),
                  Expanded(
                    child: _buildNavItem(
                      IconsaxPlusLinear.receipt,
                      IconsaxPlusBold.receipt_1,
                      'Giao dịch',
                      2,
                    ),
                  ),
                  Expanded(
                    child: _buildNavItem(
                      IconsaxPlusLinear.profile_circle,
                      IconsaxPlusBold.profile_circle,
                      'Tôi',
                      3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQrFab(BuildContext context) {
    return Tooltip(
      message: 'Quét mã QR',
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.brandGradient,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: AppShadows.brandButton,
        ),
        child: FloatingActionButton(
          onPressed: () async {
            final status = await Permission.camera.request();
            if (status.isGranted) {
              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const QrMainScreen()),
                );
              }
            } else {
              if (context.mounted) {
                SnackbarUtils.info(
                  context,
                  'Cần quyền camera để sử dụng chức năng này',
                );
              }
            }
          },
          elevation: 0,
          highlightElevation: 0,
          backgroundColor: Colors.transparent,
          shape: const CircleBorder(),
          child: const Icon(
            IconsaxPlusLinear.scan_barcode,
            color: Colors.white,
            size: 26,
          ),
        ),
      ),
    );
  }

  Widget _buildHomeContent(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: _onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
          children: [
            _buildWalletBalanceContainer(context),
            const SizedBox(height: 16),
            _buildQuickActions(context),
            const SizedBox(height: 18),
            _buildUtilList(context),
            const SizedBox(height: 22),
            _buildSectionTitle('Đáng xem tuần này'),
            const SizedBox(height: 12),
            PromoHorizontalList(
              items: _weeklyWatchMovies,
              buttonLabel: 'Đặt vé',
              onActionTap: () => _showDevelopingNotification(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showDevelopingNotification(BuildContext context) {
    SnackbarUtils.developing(
      context,
      message: 'Tính năng đang phát triển',
    );
  }

  Widget _buildSectionTitle(String title, {String? action}) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
        const SizedBox(width: 8),
        Text(title, style: AppTypography.sectionTitle),
        const Spacer(),
        if (action != null)
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            onTap: () => _showDevelopingNotification(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 2),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: AppColors.primaryDark,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.brandGradient,
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/default_avatar.png',
                  width: 42,
                  height: 42,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 42,
                    height: 42,
                    color: AppColors.primarySoft,
                    child: const Icon(
                      IconsaxPlusBold.user,
                      color: AppColors.primaryDark,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Xin chào,', style: AppTypography.caption),
                Obx(() {
                  final liveName = _userController.fullName.value.trim();
                  return Text(
                    liveName.isNotEmpty ? liveName : _fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.beVietnamPro(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  );
                }),
              ],
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderSubtle),
              boxShadow: AppShadows.floatingControl,
            ),
            child: IconButton(
              tooltip: 'Thông báo',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              onPressed: () => _showDevelopingNotification(context),
              icon: const Icon(
                IconsaxPlusLinear.notification,
                color: AppColors.textPrimary,
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletBalanceContainer(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.heroCardGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.28),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -42,
            child: Container(
              width: 156,
              height: 156,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            right: 48,
            bottom: -58,
            child: Container(
              width: 118,
              height: 118,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 14,
            child: Icon(
              IconsaxPlusBold.wallet_3,
              color: Colors.white.withValues(alpha: 0.16),
              size: 60,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Số dư khả dụng',
                      style: GoogleFonts.beVietnamPro(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: _isHidenWalletBalance
                          ? 'Hiện số dư'
                          : 'Ẩn số dư',
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        onTap: () {
                          setState(() {
                            _isHidenWalletBalance = !_isHidenWalletBalance;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isHidenWalletBalance
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            IconsaxPlusBold.shield_tick,
                            size: 13,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'LumaPay',
                            style: GoogleFonts.beVietnamPro(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Obx(() {
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _isHidenWalletBalance ? '• • • • • • • •' : _liveBalance,
                      style: AppTypography.balanceAmount.copyWith(
                        letterSpacing: _isHidenWalletBalance ? 2.5 : -0.5,
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 14),
                if (!_hasPin)
                  Material(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      onTap: () => _showCreatePinDialog(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              IconsaxPlusBold.lock_1,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Thiết lập mã PIN giao dịch',
                              style: GoogleFonts.beVietnamPro(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      'Ví chính • VND',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: AppDecorations.card(radius: AppRadius.lg),
      child: Row(
        children: [
          Expanded(
            child: _buildQuickAction(IconsaxPlusBold.wallet_add_1, 'Nạp tiền', () {
              if (!_hasPin) {
                _showCreatePinDialog(context);
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TopUpWithdrawScreen(
                    walletBalance: _liveBalance,
                    isTopUpTab: true,
                    checkBankLinkOnOpen: true,
                  ),
                ),
              );
            }),
          ),
          Expanded(
            child: _buildQuickAction(IconsaxPlusBold.wallet_minus, 'Rút tiền', () {
              if (!_hasPin) {
                _showCreatePinDialog(context);
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TopUpWithdrawScreen(
                    walletBalance: _liveBalance,
                    isTopUpTab: false,
                    checkBankLinkOnOpen: true,
                  ),
                ),
              );
            }),
          ),
          Expanded(
            child: _buildQuickAction(IconsaxPlusBold.send_2, 'Chuyển tiền', () {
              if (!_hasPin) {
                _showCreatePinDialog(context);
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ContactListScreen(),
                ),
              );
            }),
          ),
          Expanded(
            child: _buildQuickAction(IconsaxPlusBold.card_pos, 'Ví trả sau', () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PostpaidScreen()),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String text, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconBadge(
                icon: icon,
                highlight: const Color(0xFFF472B6),
                accent: AppColors.primaryDark,
                size: 52,
                iconSize: 25,
              ),
              const SizedBox(height: 8),
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.beVietnamPro(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUtilList(BuildContext context) {
    const items = <_HomeUtilItem>[
      _HomeUtilItem(
        icon: IconsaxPlusBold.mobile,
        label: 'Điện thoại',
        highlight: Color(0xFFFB7185),
        accent: Color(0xFFE11D48),
      ),
      _HomeUtilItem(
        icon: IconsaxPlusBold.graph,
        label: 'Quản lý chi tiêu',
        highlight: Color(0xFF818CF8),
        accent: Color(0xFF4338CA),
      ),
      _HomeUtilItem(
        icon: IconsaxPlusBold.flash_1,
        label: 'Điện',
        highlight: Color(0xFFFBBF24),
        accent: Color(0xFFD97706),
      ),
      _HomeUtilItem(
        icon: IconsaxPlusBold.card_coin,
        label: 'Thẻ cào',
        highlight: Color(0xFFFB923C),
        accent: Color(0xFFEA580C),
      ),
      _HomeUtilItem(
        icon: IconsaxPlusBold.drop,
        label: 'Nước',
        highlight: Color(0xFF38BDF8),
        accent: Color(0xFF0284C7),
      ),
      _HomeUtilItem(
        icon: IconsaxPlusBold.airplane,
        label: 'Vé máy bay',
        highlight: Color(0xFFA78BFA),
        accent: Color(0xFF7C3AED),
      ),
      _HomeUtilItem(
        icon: IconsaxPlusBold.wifi,
        label: 'Internet',
        highlight: Color(0xFF34D399),
        accent: Color(0xFF059669),
      ),
      _HomeUtilItem(
        icon: IconsaxPlusBold.category_2,
        label: 'Xem thêm',
        highlight: Color(0xFF94A3B8),
        accent: Color(0xFF475569),
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
      decoration: AppDecorations.card(radius: AppRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Tiện ích', action: 'Xem tất cả'),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 6,
            childAspectRatio: 0.84,
            children: [
              for (final item in items) _buildUtilIcon(context, item),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUtilIcon(BuildContext context, _HomeUtilItem item) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showDevelopingNotification(context),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconBadge(
                icon: item.icon,
                highlight: item.highlight,
                accent: item.accent,
                size: 50,
                iconSize: 24,
              ),
              const SizedBox(height: 7),
              Text(
                item.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.beVietnamPro(
                  fontSize: 11.8,
                  fontWeight: FontWeight.w500,
                  height: 1.22,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
    int index,
  ) {
    final isSelected = _selectedIndex == index;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          if (_selectedIndex != index) {
            setState(() => _selectedIndex = index);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primarySoft.withValues(alpha: 0.85)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Icon(
                  isSelected ? activeIcon : icon,
                  size: 22,
                  color: isSelected
                      ? AppColors.primaryDark
                      : AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.beVietnamPro(
                  color: isSelected
                      ? AppColors.primaryDark
                      : AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreatePinDialog(BuildContext context) {
    showSmoothPinBottomSheet(
      context: context,
      builder: (context) {
        return CreatePinBottomSheet(
          onCreatePin: (pin) async {
            return await _userService.createPin(pin);
          },
          onSuccess: () {
            setState(() {
              _hasPin = true;
            });
            SnackbarUtils.success(context, 'Tạo mã pin thành công');
          },
        );
      },
    );
  }

  Future<void> _onRefresh() async {
    try {
      await ConnectivityService.instance.refresh();
      if (!ConnectivityService.instance.isConnected) {
        if (mounted) {
          SnackbarUtils.failure(
            context,
            ApiErrorHandler.offlineMessage,
            title: 'Mất kết nối internet',
          );
        }
        return;
      }

      final result = await _userService.getMe();
      final homeData = await _appDataService.fetchHomeData();

      if (result['is_success'] != true || result['user_id'] == null) {
        if (mounted) {
          SnackbarUtils.failure(
            context,
            result['message']?.toString() ?? ApiErrorHandler.noResponseMessage(),
            title: result['is_offline'] == true ? 'Mất kết nối internet' : null,
          );
        }
        return;
      }

      final nextFullName = (result['full_name'] ?? '').toString().trim();
      _userController.setUserData(
        newId: result['user_id'].toString(),
        newPhone: (result['phone'] ?? '').toString(),
        newFullName: nextFullName.isNotEmpty
            ? nextFullName
            : _userController.fullName.value,
        newBalance: (homeData['balance'] ?? _userController.balance.value)
            .toString(),
        newHasPin: homeData['has_pin'] == true,
      );

      setState(() {
        _fullName = _userController.fullName.value;
        _hasPin = _userController.hasPin.value;
      });
    } catch (e) {
      if (mounted) {
        final err = ApiErrorHandler.handleError(e);
        SnackbarUtils.failure(
          context,
          err['message']?.toString() ?? 'Không thể tải dữ liệu. Vui lòng thử lại',
          title: err['is_offline'] == true ? 'Mất kết nối internet' : null,
        );
      }
    }
  }
}

class _HomeUtilItem {
  final IconData icon;
  final String label;
  final Color highlight;
  final Color accent;

  const _HomeUtilItem({
    required this.icon,
    required this.label,
    required this.highlight,
    required this.accent,
  });
}
