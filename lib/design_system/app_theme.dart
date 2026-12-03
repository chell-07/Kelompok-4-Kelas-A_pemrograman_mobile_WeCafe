import 'package:flutter/material.dart';

/// Color tokens for the WeCafe Blush-Pink & Rose design system
/// (matching the Figma screens in `lib/design_system/UIUX/*.png`), while keeping
/// neutral Slate tokens and semantic colors for the 4 order lifecycle statuses.
abstract final class AppColors {
  // Figma Blush-Pink & Rose Brand Palette
  static const Color blushBg = Color(0xFFFDEAEB);
  static const Color blushSurface = Color(0xFFFFF7F8);
  static const Color blushSoft = Color(0xFFFFDCE1);
  static const Color blushCard = Color(0xFFFDE0E5);
  static const Color blushCardStrong = Color(0xFFFFB9C5);
  static const Color blushBorder = Color(0xFFF6C6CE);
  static const Color blushBorderStrong = Color(0xFFEFABB6);
  static const Color ctaPink = Color(0xFFFFA8B8);
  static const Color rosePrimary = Color(0xFFFF8598);
  static const Color rosePrimaryDark = Color(0xFFE85D75);
  static const Color roseAccentText = Color(0xFFD94A65);
  static const Color cameraGrey = Color(0xFF9EA3AD);
  static const Color cameraAlertRed = Color(0xFFF04661);
  static const Color kitchenPill = Color(0xFFF96B85);
  static const Color kitchenDone = Color(0xFF1F9D68);
  static const Color linkBlue = Color(0xFF3B82F6);
  static const Color loginInputGrey = Color(0xFFC4C8CE);
  static const Color inputFill = Color(0xFFE5E8EE);

  // Neutral Slate Scale (used by skeletons, neutral copy, and fallbacks)
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color white = Color(0xFFFFFFFF);

  // Semantic Surface & Brand Aliases (WeCafe Blush-Rose Theme)
  static const Color background = blushBg;
  static const Color surface = white;
  static const Color surfaceSubtle = blushSurface;
  static const Color border = blushBorder;
  static const Color borderStrong = blushBorderStrong;
  static const Color primary = rosePrimary;
  static const Color primaryDark = rosePrimaryDark;

  // Typography Aliases
  static const Color textPrimary = slate700;
  static const Color textBody = slate600;
  static const Color textSecondary = slate500;
  static const Color textMuted = slate400;

  // Interactive Accent
  static const Color accent = rosePrimaryDark;
  static const Color accentDark = roseAccentText;
  static const Color accentSoft = blushSoft;
  static const Color accentBg = blushSurface;

  // Error & Offline Feedback
  static const Color error = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEF2F2);
  static const Color errorBorder = Color(0xFFFECACA);

  static const Color offlineBg = Color(0xFFFFFBEB);
  static const Color offlineText = Color(0xFFB45309);
  static const Color offlineBorder = Color(0xFFFDE68A);

  // Order Status: pending (Orange)
  static const Color statusPendingBg = Color(0xFFFFEDD5);
  static const Color statusPendingText = Color(0xFFC2410C);
  static const Color statusPendingBorder = Color(0xFFFED7AA);

  // Order Status: preparing (Blue)
  static const Color statusPreparingBg = Color(0xFFDBEAFE);
  static const Color statusPreparingText = Color(0xFF1D4ED8);
  static const Color statusPreparingBorder = Color(0xFFBFDBFE);

  // Order Status: served (Indigo)
  static const Color statusServedBg = Color(0xFFE0E7FF);
  static const Color statusServedText = Color(0xFF4338CA);
  static const Color statusServedBorder = Color(0xFFC7D2FE);

  // Order Status: paid (Green)
  static const Color statusPaidBg = Color(0xFFDCFCE7);
  static const Color statusPaidText = Color(0xFF15803D);
  static const Color statusPaidBorder = Color(0xFFBBF7D0);
}

/// Consistent spacing scale for layouts and component padding.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Consistent corner radius tokens tuned for WeCafe's rounded pill UI.
abstract final class AppRadius {
  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 20;
  static const double pill = 999;
}

/// Material 3 theme definition for WeCafe.
abstract final class AppTheme {
  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;

    const textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 1.15,
        letterSpacing: -0.5,
        color: AppColors.rosePrimaryDark,
      ),
      headlineLarge: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.4,
        color: AppColors.rosePrimaryDark,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.25,
        letterSpacing: -0.3,
        color: AppColors.rosePrimaryDark,
      ),
      headlineSmall: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: -0.2,
        color: AppColors.rosePrimaryDark,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: AppColors.rosePrimaryDark,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: AppColors.textPrimary,
      ),
      titleSmall: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: AppColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textBody,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textSecondary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        height: 1.4,
        color: AppColors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.1,
        color: AppColors.textPrimary,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.2,
        color: AppColors.rosePrimaryDark,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: 0.4,
        color: AppColors.rosePrimaryDark,
      ),
    );

    final pillShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.pill),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      splashFactory: InkRipple.splashFactory,
      splashColor: const Color(0x55FFB6C1),
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.rosePrimary,
        onPrimary: AppColors.white,
        primaryContainer: AppColors.blushSoft,
        onPrimaryContainer: AppColors.roseAccentText,
        secondary: AppColors.rosePrimaryDark,
        onSecondary: AppColors.white,
        secondaryContainer: AppColors.blushSoft,
        onSecondaryContainer: AppColors.roseAccentText,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        surfaceContainerHighest: AppColors.blushSurface,
        onSurfaceVariant: AppColors.textSecondary,
        outline: AppColors.border,
        outlineVariant: AppColors.blushSoft,
        error: AppColors.error,
        onError: AppColors.white,
        errorContainer: AppColors.errorBg,
        onErrorContainer: AppColors.error,
      ),
      textTheme: baseTextTheme.merge(textTheme),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.rosePrimaryDark,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
          color: AppColors.rosePrimaryDark,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ctaPink,
          foregroundColor: AppColors.rosePrimaryDark,
          disabledBackgroundColor: AppColors.blushSoft,
          disabledForegroundColor: AppColors.rosePrimary.withValues(alpha: 0.5),
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: pillShape,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.rosePrimaryDark,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.blushSoft,
          disabledForegroundColor: AppColors.rosePrimary.withValues(alpha: 0.5),
          elevation: 0,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          shape: pillShape,
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.blushSoft,
          foregroundColor: AppColors.rosePrimaryDark,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 0,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          side: const BorderSide(color: AppColors.borderStrong, width: 1),
          shape: pillShape,
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.rosePrimaryDark,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: pillShape,
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.loginInputGrey,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        hintStyle: const TextStyle(
          fontSize: 13.5,
          color: AppColors.slate600,
        ),
        labelStyle: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: AppColors.rosePrimaryDark,
        ),
        floatingLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.roseAccentText,
        ),
        errorStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.error,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(
            color: AppColors.rosePrimaryDark,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          borderSide: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.blushSoft,
        selectedColor: AppColors.rosePrimary,
        disabledColor: AppColors.slate100,
        secondarySelectedColor: AppColors.rosePrimary,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        labelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.rosePrimaryDark,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.white,
        ),
        side: const BorderSide(color: Colors.transparent, width: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        showCheckmark: false,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.roseAccentText,
        contentTextStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    );
  }
}
