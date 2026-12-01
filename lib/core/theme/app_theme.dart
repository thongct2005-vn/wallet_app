import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Hệ thống màu thống nhất của Ví LumaPay (giữ tông hồng brand #EC407A, đạt tương phản WCAG AA).
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFFEC407A);
  static const Color primaryDark = Color(0xFFD81B60);
  static const Color primaryDeep = Color(0xFFB81450);
  static const Color primaryLight = Color(0xFFF48FB1);
  static const Color primarySoft = Color(0xFFFCE4EC);
  static const Color primaryTint = Color(0xFFFFF2F6);

  // Surfaces
  static const Color background = Color(0xFFFAF6F8);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFFAF7F9);
  static const Color surfaceDisabled = Color(0xFFF1ECF0);

  // Typography (đạt tương phản >= 4.5:1 trên nền sáng)
  static const Color textPrimary = Color(0xFF18141E);
  static const Color textSecondary = Color(0xFF4A4453);
  static const Color textMuted = Color(0xFF6B6573);
  static const Color textDisabled = Color(0xFF9C96A5);

  // Borders & Dividers
  static const Color border = Color(0xFFE7DFE5);
  static const Color borderSubtle = Color(0xFFF0E8EE);
  static const Color divider = Color(0xFFEEE8EC);

  // Semantic
  static const Color success = Color(0xFF1E8E4E);
  static const Color successBg = Color(0xFFEAF8EF);
  static const Color error = Color(0xFFD92D20);
  static const Color errorBg = Color(0xFFFEF3F2);
  static const Color warning = Color(0xFFB55D00);
  static const Color warningBg = Color(0xFFFFF7ED);
  static const Color info = Color(0xFF2563EB);
  static const Color infoBg = Color(0xFFEFF6FF);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF2548B), primaryDark],
  );

  static const LinearGradient heroCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF45B93), Color(0xFFE22368), primaryDeep],
    stops: [0.0, 0.55, 1.0],
  );

  static List<Color> get headerWashColors => [
    primary.withValues(alpha: 0.20),
    primaryLight.withValues(alpha: 0.07),
    background.withValues(alpha: 0.0),
  ];
}

abstract final class AppRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double pill = 999;
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

abstract final class AppShadows {
  static final List<BoxShadow> card = [
    BoxShadow(
      color: const Color(0xFF2B1320).withValues(alpha: 0.055),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];

  static final List<BoxShadow> cardSubtle = [
    BoxShadow(
      color: const Color(0xFF2B1320).withValues(alpha: 0.04),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ];

  static final List<BoxShadow> brandButton = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.30),
      blurRadius: 14,
      offset: const Offset(0, 6),
    ),
  ];

  static final List<BoxShadow> floatingControl = [
    BoxShadow(
      color: const Color(0xFF2B1320).withValues(alpha: 0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}

abstract final class AppDecorations {
  static BoxDecoration card({
    double radius = AppRadius.lg,
    Color color = AppColors.surface,
    bool bordered = true,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: bordered ? Border.all(color: AppColors.borderSubtle, width: 1) : null,
    boxShadow: AppShadows.card,
  );
}

/// TextStyle được cache sẵn (Be Vietnam Pro — tối ưu dấu tiếng Việt & không cấp phát lại khi mở bàn phím).
abstract final class AppTypography {
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static final TextStyle appBarTitle = GoogleFonts.beVietnamPro(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
  );

  static final TextStyle heading = GoogleFonts.beVietnamPro(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.28,
    letterSpacing: -0.35,
  );

  static final TextStyle sectionTitle = GoogleFonts.beVietnamPro(
    fontSize: 16.5,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    letterSpacing: -0.2,
  );

  static final TextStyle subtitle = GoogleFonts.beVietnamPro(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.48,
  );

  static final TextStyle fieldLabel = GoogleFonts.beVietnamPro(
    fontSize: 13.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static final TextStyle input = GoogleFonts.beVietnamPro(
    fontSize: 16.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFeatures: tabularFigures,
  );

  static final TextStyle inputHint = GoogleFonts.beVietnamPro(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textDisabled,
  );

  static final TextStyle body = GoogleFonts.beVietnamPro(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.45,
  );

  static final TextStyle bodyMuted = GoogleFonts.beVietnamPro(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
    height: 1.42,
  );

  static final TextStyle caption = GoogleFonts.beVietnamPro(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
    height: 1.35,
  );

  static final TextStyle error = GoogleFonts.beVietnamPro(
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: AppColors.error,
    height: 1.38,
  );

  static final TextStyle buttonPrimary = GoogleFonts.beVietnamPro(
    fontSize: 15.5,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.1,
  );

  static final TextStyle buttonDisabled = GoogleFonts.beVietnamPro(
    fontSize: 15.5,
    fontWeight: FontWeight.w700,
    color: AppColors.textDisabled,
  );

  static final TextStyle balanceAmount = GoogleFonts.beVietnamPro(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: -0.5,
    fontFeatures: tabularFigures,
  );
}

abstract final class AppTheme {
  static ThemeData light() {
    final baseTextTheme = GoogleFonts.beVietnamProTextTheme(
      ThemeData.light().textTheme,
    ).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      // Nền đặc 100% (không dùng alpha < 1) để tránh lộ nền đen gốc của RenderView
      // làm màn Home bị giảm độ sáng sau khi transition quay lại kết thúc.
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.primaryDark,
        surface: AppColors.background,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        outline: AppColors.border,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(
            fallbackColor: AppColors.background,
          ),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(
            backgroundColor: AppColors.background,
          ),
          TargetPlatform.linux: ZoomPageTransitionsBuilder(
            backgroundColor: AppColors.background,
          ),
        },
      ),
      textTheme: baseTextTheme,
      primaryTextTheme: baseTextTheme,
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: AppTypography.fieldLabel,
        floatingLabelStyle: AppTypography.fieldLabel.copyWith(
          color: AppColors.primaryDark,
        ),
        hintStyle: AppTypography.inputHint,
        errorStyle: AppTypography.error,
        helperStyle: AppTypography.caption,
        suffixStyle: AppTypography.bodyMuted,
        prefixStyle: AppTypography.body,
      ),
      snackBarTheme: SnackBarThemeData(
        contentTextStyle: AppTypography.body.copyWith(color: Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        titleTextStyle: AppTypography.appBarTitle,
        contentTextStyle: AppTypography.body.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: AppTypography.appBarTitle,
      ),
    );
  }
}

