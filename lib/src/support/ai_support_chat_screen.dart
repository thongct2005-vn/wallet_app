import 'dart:async';

import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/utils/dialog_utils.dart';
import 'package:app/core/utils/format_utils.dart';
import 'package:app/core/utils/snackbar_utils.dart';
import 'package:app/core/widgets/app_icon_badge.dart';
import 'package:app/core/widgets/circle_back_button.dart';
import 'package:app/src/services/ai_support_service.dart';
import 'package:app/src/transfer/transfer_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

class AiSupportChatScreen extends StatefulWidget {
  final String? initialDraft;

  const AiSupportChatScreen({super.key, this.initialDraft});

  @override
  State<AiSupportChatScreen> createState() => _AiSupportChatScreenState();
}

class _AiSupportChatScreenState extends State<AiSupportChatScreen> {
  static const List<String> _quickQuestions = [
    'Cách nạp tiền vào ví?',
    'Điều kiện mở Ví trả sau?',
    'Cách xác thực eKYC?',
    'Hạn mức giao dịch là bao nhiêu?',
  ];

  final AiSupportService _service = AiSupportService();
  final TextEditingController _inputController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  // Chỉ đổi 1 lần khi focus/unfocus (không cập nhật từng frame bàn phím) để tránh relayout ListView gây giật.
  final ValueNotifier<bool> _hasInputFocusNotifier = ValueNotifier<bool>(false);

  final List<Map<String, dynamic>> _messages = [];
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  bool _isSending = false;
  bool _hasMore = false;
  String? _nextBeforeId;
  String? _loadError;

  int _violationCount = 0;
  int _maxViolations = 3;
  int _lockMinutes = 15;
  int _remainingLockSeconds = 0;
  String _merchantSupportPhone = '';
  Timer? _lockTimer;

  bool get _isLocked => _remainingLockSeconds > 0;

  @override
  void initState() {
    super.initState();
    _inputFocusNode.addListener(_handleFocusChange);
    if (widget.initialDraft != null && widget.initialDraft!.trim().isNotEmpty) {
      _inputController.text = widget.initialDraft!.trim();
    }
    _loadInitialHistory();
  }

  void _handleFocusChange() {
    final focused = _inputFocusNode.hasFocus;
    if (_hasInputFocusNotifier.value == focused) return;
    _hasInputFocusNotifier.value = focused;
    if (focused && _messages.isNotEmpty) {
      _scrollToBottom(jump: true);
    }
  }

  @override
  void dispose() {
    _lockTimer?.cancel();
    _inputFocusNode.removeListener(_handleFocusChange);
    _inputController.dispose();
    _inputFocusNode.dispose();
    _scrollController.dispose();
    _hasInputFocusNotifier.dispose();
    super.dispose();
  }

  void _applyGuard(dynamic rawGuard) {
    if (rawGuard is! Map) return;
    final guard = Map<String, dynamic>.from(rawGuard);
    final int vCount = (guard['violation_count'] as num?)?.toInt() ?? 0;
    final int maxV = (guard['max_violations'] as num?)?.toInt() ?? 3;
    final int lockMin = (guard['lock_minutes'] as num?)?.toInt() ?? 15;
    final bool locked = guard['is_locked'] == true;
    int remSec = (guard['remaining_seconds'] as num?)?.toInt() ?? 0;

    if (locked && remSec <= 0 && guard['locked_until'] != null) {
      final until = DateTime.tryParse(guard['locked_until'].toString());
      if (until != null) {
        remSec = until.difference(DateTime.now()).inSeconds;
      }
    }

    _violationCount = vCount;
    _maxViolations = maxV;
    _lockMinutes = lockMin;
    _remainingLockSeconds = locked && remSec > 0 ? remSec : 0;

    _lockTimer?.cancel();
    if (_remainingLockSeconds > 0) {
      _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() {
          if (_remainingLockSeconds > 1) {
            _remainingLockSeconds -= 1;
          } else {
            _remainingLockSeconds = 0;
            _violationCount = 0;
            timer.cancel();
          }
        });
      });
    }
  }

  Future<void> _loadInitialHistory() async {
    setState(() {
      _isInitialLoading = true;
      _loadError = null;
    });
    final res = await _service.getHistory(limit: 25);
    if (!mounted) return;
    if (res['is_success'] == true && res['data'] is Map) {
      final data = Map<String, dynamic>.from(res['data'] as Map);
      final rawMsgs = (data['messages'] as List?) ?? const [];
      setState(() {
        _messages
          ..clear()
          ..addAll(
            rawMsgs.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
          );
        _hasMore = data['has_more'] == true;
        _nextBeforeId = data['next_before_id']?.toString();
        _merchantSupportPhone =
            data['merchant_support_phone']?.toString() ?? '';
        _applyGuard(data['guard']);
        _isInitialLoading = false;
      });
      _scrollToBottom(jump: true);
    } else {
      setState(() {
        _isInitialLoading = false;
        _loadError =
            res['message']?.toString() ?? 'Không thể tải lịch sử trò chuyện';
      });
    }
  }

  Future<void> _loadOlderMessages() async {
    if (_isLoadingMore || !_hasMore || _nextBeforeId == null) return;
    setState(() => _isLoadingMore = true);
    final double prevMax = _scrollController.hasClients
        ? _scrollController.position.maxScrollExtent
        : 0;
    final double prevOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0;

    final res = await _service.getHistory(limit: 25, beforeId: _nextBeforeId);
    if (!mounted) return;
    if (res['is_success'] == true && res['data'] is Map) {
      final data = Map<String, dynamic>.from(res['data'] as Map);
      final rawMsgs = (data['messages'] as List?) ?? const [];
      final older = rawMsgs
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      setState(() {
        _messages.insertAll(0, older);
        _hasMore = data['has_more'] == true;
        _nextBeforeId = data['next_before_id']?.toString();
        _isLoadingMore = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        final double newMax = _scrollController.position.maxScrollExtent;
        final double delta = newMax - prevMax;
        if (delta > 0) {
          _scrollController.jumpTo(prevOffset + delta);
        }
      });
    } else {
      setState(() => _isLoadingMore = false);
      SnackbarUtils.failure(
        context,
        res['message']?.toString() ?? 'Không thể tải thêm tin nhắn cũ',
      );
    }
  }

  Future<void> _sendMessage([String? presetText]) async {
    if (_isSending || _isLocked) return;
    final text = (presetText ?? _inputController.text).trim();
    if (text.isEmpty) return;

    if (presetText == null) {
      _inputController.clear();
    }
    final tempId = 'temp-${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      _isSending = true;
      _messages.add({
        'id': tempId,
        'role': 'user',
        'content': text,
        'category': 'WALLET_SUPPORT',
        'violation': false,
        'created_at': DateTime.now().toIso8601String(),
      });
    });
    _scrollToBottom();

    final res = await _service.sendMessage(text);
    if (!mounted) return;

    if (res['is_success'] == true && res['data'] is Map) {
      final data = Map<String, dynamic>.from(res['data'] as Map);
      final userMsg = data['user_message'];
      final botMsg = data['assistant_message'];
      setState(() {
        _messages.removeWhere((m) => m['id'] == tempId);
        if (userMsg is Map) {
          _messages.add(Map<String, dynamic>.from(userMsg));
        }
        if (botMsg is Map) {
          _messages.add(Map<String, dynamic>.from(botMsg));
        }
        _applyGuard(data['guard']);
        _isSending = false;
      });
      _scrollToBottom();
    } else {
      setState(() {
        _messages.removeWhere((m) => m['id'] == tempId);
        if (res['data'] is Map && (res['data'] as Map)['guard'] != null) {
          _applyGuard((res['data'] as Map)['guard']);
        }
        _isSending = false;
      });
      if (_inputController.text.isEmpty && !_isLocked) {
        _inputController.text = text;
      }
      SnackbarUtils.failure(
        context,
        res['message']?.toString() ?? 'Không thể gửi tin nhắn lúc này',
      );
    }
  }

  Future<void> _confirmClearHistory() async {
    if (_messages.isEmpty) return;
    bool confirmed = false;
    await DialogUtils.showConfirmation(
      context,
      title: 'Xóa lịch sử trò chuyện',
      message:
          'Bạn có muốn xóa toàn bộ tin nhắn đã lưu với Trợ lý AI không? Hành động này không thể hoàn tác.',
      cancelText: 'Hủy',
      confirmText: 'Xóa',
      onConfirm: () => confirmed = true,
    );
    if (!confirmed || !mounted) return;

    final res = await _service.clearHistory();
    if (!mounted) return;
    if (res['is_success'] == true) {
      setState(() {
        _messages.clear();
        _hasMore = false;
        _nextBeforeId = null;
      });
      SnackbarUtils.success(context, 'Đã xóa lịch sử trò chuyện');
    } else {
      SnackbarUtils.failure(
        context,
        res['message']?.toString() ?? 'Không thể xóa lịch sử trò chuyện',
      );
    }
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  String _formatCountdown(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _formatMessageTime(dynamic raw) {
    if (raw == null) return '';
    try {
      final dt = DateTime.parse(raw.toString());
      return FormatUtils.formatDateTime(dt);
    } catch (_) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return FreezeKeyboardMediaQuery(
      child: Scaffold(
        backgroundColor: AppColors.background,
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          scrolledUnderElevation: 0.5,
          leadingWidth: 58,
          leading: Center(
            child: CircleBackButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                Navigator.pop(context);
              },
            ),
          ),
        titleSpacing: 6,
        title: Row(
          children: [
            const AppIconBadge(
              icon: IconsaxPlusBold.headphone,
              highlight: Color(0xFFF472B6),
              accent: AppColors.primaryDark,
              size: 38,
              iconSize: 19,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Trợ lý AI LumaPay',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Hỗ trợ tư vấn 24/7',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_messages.isNotEmpty)
            Center(
              child: Container(
                height: 40,
                width: 40,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.borderSubtle),
                  shape: BoxShape.circle,
                  color: AppColors.surface.withValues(alpha: 0.94),
                  boxShadow: AppShadows.floatingControl,
                ),
                child: IconButton(
                  tooltip: 'Làm mới cuộc trò chuyện',
                  onPressed: _confirmClearHistory,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(width: 44, height: 44),
                  icon: const Icon(
                    IconsaxPlusLinear.broom,
                    size: 19,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
        ],
      ),
        body: Stack(
          children: [
            Column(
              children: [
                if (_isLocked)
                  _buildLockBanner()
                else if (_violationCount > 0)
                  _buildViolationWarningBanner(),
                Expanded(
                  child: RepaintBoundary(child: _buildBody()),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: KeyboardTranslate(
                child: _buildInputBar(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLockBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      color: AppColors.errorBg,
      child: Row(
        children: [
          const Icon(
            IconsaxPlusBold.lock_1,
            size: 18,
            color: AppColors.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bạn đang bị tạm khóa chat do gửi câu hỏi không hợp lệ $_maxViolations lần. Mở khóa sau ${_formatCountdown(_remainingLockSeconds)}.',
              style: GoogleFonts.beVietnamPro(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViolationWarningBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: AppColors.warningBg,
      child: Row(
        children: [
          const Icon(
            IconsaxPlusBold.warning_2,
            size: 16,
            color: AppColors.warning,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Cảnh báo nội dung không hợp lệ: $_violationCount/$_maxViolations (đạt $_maxViolations lần sẽ tạm khóa chat $_lockMinutes phút).',
              style: GoogleFonts.beVietnamPro(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (_loadError != null && _messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                IconsaxPlusBold.warning_2,
                size: 42,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              Text(
                _loadError!,
                textAlign: TextAlign.center,
                style: AppTypography.body,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadInitialHistory,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    if (_messages.isEmpty && !_isSending) {
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: AppDecorations.card(radius: AppRadius.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào! Mình có thể giúp gì cho bạn?',
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: 6),
                Text(
                  'Hỏi mình mọi thắc mắc về ví LumaPay: nạp/rút tiền, chuyển tiền, quét mã QR, định danh eKYC, Ví trả sau, hạn mức hay bảo mật tài khoản.',
                  style: AppTypography.bodyMuted,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final q in _quickQuestions)
                      ActionChip(
                        label: Text(
                          q,
                          style: GoogleFonts.beVietnamPro(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        backgroundColor: AppColors.primaryTint,
                        side: const BorderSide(color: AppColors.primarySoft),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        onPressed: _isLocked ? null : () => _sendMessage(q),
                      ),
                  ],
                ),
              ],
            ),
          ),
          _buildBottomListSpacer(),
        ],
      );
    }

    final int extraTop = _hasMore ? 1 : 0;
    final int typingItem = _isSending ? 1 : 0;
    // +1 cho khoảng đệm cuối cùng tránh thanh nhập liệu/bàn phím che tin nhắn mới nhất
    final int itemCount = extraTop + _messages.length + typingItem + 1;

    return ListView.builder(
      controller: _scrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index == itemCount - 1) {
          return _buildBottomListSpacer();
        }
        if (_hasMore && index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Center(
              child: TextButton(
                onPressed: _isLoadingMore ? null : _loadOlderMessages,
                child: _isLoadingMore
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : Text(
                        'Tải tin nhắn cũ hơn',
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
              ),
            ),
          );
        }

        final int msgIndex = index - extraTop;
        if (_isSending && msgIndex == _messages.length) {
          return _buildTypingBubble();
        }

        return _buildMessageBubble(_messages[msgIndex]);
      },
    );
  }

  Widget _buildBottomListSpacer() {
    // Dùng SafeArea (nằm dưới FreezeKeyboardMediaQuery) thay vì MediaQuery.of(context) của State
    // để _AiSupportChatScreenState không đăng ký vào root MediaQuery và không bị rebuild từng frame bàn phím.
    return SafeArea(
      top: false,
      child: ValueListenableBuilder<bool>(
        valueListenable: _hasInputFocusNotifier,
        builder: (_, hasFocus, _) => SizedBox(height: hasFocus ? 380 : 88),
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> msg) {
    final bool isUser = msg['role'] == 'user';
    final String content = msg['content']?.toString() ?? '';
    final String category = msg['category']?.toString() ?? '';
    final bool isViolation = msg['violation'] == true || category == 'INVALID';
    final bool isMerchant = !isUser && category == 'MERCHANT';
    final String timeStr = _formatMessageTime(msg['created_at']);

    if (isUser) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(6),
                ),
                boxShadow: AppShadows.cardSubtle,
              ),
              child: Text(
                content,
                style: GoogleFonts.beVietnamPro(
                  fontSize: 14,
                  height: 1.45,
                  color: Colors.white,
                ),
              ),
            ),
            if (timeStr.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                timeStr,
                style: GoogleFonts.beVietnamPro(
                  fontSize: 10.5,
                  color: AppColors.textDisabled,
                ),
              ),
            ],
          ],
        ),
      );
    }

    final Color bgColor = isViolation
        ? AppColors.errorBg
        : isMerchant
        ? AppColors.infoBg
        : AppColors.surface;
    final Color borderColor = isViolation
        ? AppColors.error.withValues(alpha: 0.28)
        : isMerchant
        ? AppColors.info.withValues(alpha: 0.28)
        : AppColors.borderSubtle;
    final Color textColor = isViolation ? AppColors.error : AppColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 36),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(top: 2, right: 8),
            decoration: BoxDecoration(
              color: isViolation ? AppColors.errorBg : AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isViolation ? IconsaxPlusBold.warning_2 : IconsaxPlusBold.headphone,
              size: 16,
              color: isViolation ? AppColors.error : AppColors.primaryDark,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                    ),
                    border: Border.all(color: borderColor),
                    boxShadow: AppShadows.cardSubtle,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        content,
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 14,
                          height: 1.48,
                          color: textColor,
                        ),
                      ),
                      if (isMerchant && _merchantSupportPhone.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: _merchantSupportPhone),
                            );
                            SnackbarUtils.success(
                              context,
                              'Đã sao chép SĐT $_merchantSupportPhone',
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppRadius.xs),
                              border: Border.all(
                                color: AppColors.info.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  IconsaxPlusBold.call,
                                  size: 14,
                                  color: AppColors.info,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Sao chép SĐT: $_merchantSupportPhone',
                                  style: GoogleFonts.beVietnamPro(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.info,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (timeStr.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    timeStr,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 10.5,
                      color: AppColors.textDisabled,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingBubble() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 64),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            margin: const EdgeInsets.only(right: 8),
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              IconsaxPlusBold.headphone,
              size: 16,
              color: AppColors.primaryDark,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Trợ lý AI đang trả lời...',
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: (_isLocked || _isSending)
                      ? null
                      : () => requestKeyboardFocus(_inputFocusNode),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _isLocked
                          ? AppColors.surfaceDisabled
                          : AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: RepaintBoundary(
                      child: TextField(
                        controller: _inputController,
                        focusNode: _inputFocusNode,
                        enabled: !_isLocked && !_isSending,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: 1000,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          hintText: _isLocked
                              ? 'Chat đang tạm khóa (${_formatCountdown(_remainingLockSeconds)})'
                              : 'Nhập câu hỏi cần hỗ trợ...',
                          hintStyle: GoogleFonts.beVietnamPro(
                            fontSize: 14,
                            color: AppColors.textDisabled,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: (_isLocked || _isSending)
                      ? null
                      : AppColors.brandGradient,
                  color: (_isLocked || _isSending)
                      ? AppColors.surfaceDisabled
                      : null,
                ),
                child: IconButton(
                  tooltip: 'Gửi',
                  onPressed: (_isLocked || _isSending) ? null : () => _sendMessage(),
                  icon: Icon(
                    IconsaxPlusBold.send_2,
                    size: 20,
                    color: (_isLocked || _isSending)
                        ? AppColors.textDisabled
                        : Colors.white,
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

