import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'premium_design_tokens.dart';

/// Premium Typography System
/// Enhanced type scale optimized for Arabic (Tajawal) and English (Inter)
class PremiumTypography {
  // ========== FONT FAMILIES ==========

  /// Primary font for Arabic
  static const String fontFamilyArabic = 'Tajawal';

  /// Primary font for English
  static const String fontFamilyEnglish = 'Inter';

  /// Alternative Arabic fonts
  static const List<String> arabicFontStack = [
    'Tajawal',
    'Cairo',
    'IBM Plex Sans Arabic',
    'Almarai',
    'Readex Pro',
    'Noto Sans Arabic',
  ];

  /// Alternative English fonts
  static const List<String> englishFontStack = [
    'Inter',
    'SF Pro Display',
    '-apple-system',
    'BlinkMacSystemFont',
  ];

  // ========== DISPLAY STYLES (Hero sections) ==========

  /// Display - 56px / 64px, weight: 700
  static TextStyle display(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 56,
      height: 64 / 56,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.02 * 56,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  // ========== HEADING STYLES ==========

  /// H1 - 48px / 56px, weight: 700
  static TextStyle h1(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 48,
      height: 56 / 48,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.02 * 48,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  /// H2 - 36px / 44px, weight: 600
  static TextStyle h2(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 36,
      height: 44 / 36,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.01 * 36,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  /// H3 - 30px / 38px, weight: 600
  static TextStyle h3(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 30,
      height: 38 / 30,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.01 * 30,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  /// H4 - 24px / 32px, weight: 600
  static TextStyle h4(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  /// H5 - 20px / 28px, weight: 600
  static TextStyle h5(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 20,
      height: 28 / 20,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  // ========== BODY STYLES ==========

  /// Body Large - 18px / 28px, weight: 400
  static TextStyle bodyLg(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 18,
      height: 28 / 18,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  /// Body Base - 16px / 24px, weight: 400
  static TextStyle bodyBase(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  /// Body Small - 14px / 20px, weight: 400
  static TextStyle bodySm(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  /// Body Extra Small - 12px / 16px, weight: 400
  static TextStyle bodyXs(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.01 * 12,
      color: PremiumDesignTokens.getTextColor(context, secondary: true),
    );
  }

  // ========== LABEL STYLES ==========

  /// Label - 14px / 20px, weight: 500
  static TextStyle label(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.01 * 14,
      color: PremiumDesignTokens.getTextColor(context),
    );
  }

  /// Button Text - 16px / 24px, weight: 600
  static TextStyle button(BuildContext context, {bool isArabic = true}) {
    return _getBaseStyle(isArabic).copyWith(
      fontSize: 16,
      height: 24 / 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.01 * 16,
      color: PremiumDesignTokens.white,
    );
  }

  // ========== HELPER METHODS ==========

  /// Get base text style based on language
  static TextStyle _getBaseStyle(bool isArabic) {
    if (isArabic) {
      return GoogleFonts.tajawal();
    } else {
      return GoogleFonts.inter();
    }
  }

  /// Get text style with custom color
  static TextStyle withColor(TextStyle style, Color color) {
    return style.copyWith(color: color);
  }

  /// Get text style with custom weight
  static TextStyle withWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(fontWeight: weight);
  }

  /// Get text style with custom size
  static TextStyle withSize(TextStyle style, double size) {
    return style.copyWith(fontSize: size);
  }

  /// Detect if current locale is Arabic
  static bool isArabicLocale(BuildContext context) {
    return Localizations.localeOf(context).languageCode == 'ar';
  }

  /// Get appropriate text style based on locale
  static TextStyle getLocalizedStyle(
    BuildContext context,
    TextStyle Function(BuildContext, {bool isArabic}) styleBuilder,
  ) {
    final isArabic = isArabicLocale(context);
    return styleBuilder(context, isArabic: isArabic);
  }

  // ========== RESPONSIVE TYPOGRAPHY ==========

  /// Get responsive heading size
  static TextStyle responsiveHeading(
    BuildContext context, {
    bool isArabic = true,
  }) {
    if (PremiumDesignTokens.isMobile(context)) {
      return h3(context, isArabic: isArabic);
    } else if (PremiumDesignTokens.isTablet(context)) {
      return h2(context, isArabic: isArabic);
    } else {
      return h1(context, isArabic: isArabic);
    }
  }

  /// Get responsive body text
  static TextStyle responsiveBody(
    BuildContext context, {
    bool isArabic = true,
  }) {
    if (PremiumDesignTokens.isMobile(context)) {
      return bodySm(context, isArabic: isArabic);
    } else {
      return bodyBase(context, isArabic: isArabic);
    }
  }

  // ========== TEXT THEME BUILDER ==========

  /// Build complete TextTheme for Material
  static TextTheme buildTextTheme(BuildContext context,
      {bool isArabic = true}) {
    return TextTheme(
      displayLarge: display(context, isArabic: isArabic),
      displayMedium: h1(context, isArabic: isArabic),
      displaySmall: h2(context, isArabic: isArabic),
      headlineLarge: h2(context, isArabic: isArabic),
      headlineMedium: h3(context, isArabic: isArabic),
      headlineSmall: h4(context, isArabic: isArabic),
      titleLarge: h4(context, isArabic: isArabic),
      titleMedium: h5(context, isArabic: isArabic),
      titleSmall: label(context, isArabic: isArabic),
      bodyLarge: bodyLg(context, isArabic: isArabic),
      bodyMedium: bodyBase(context, isArabic: isArabic),
      bodySmall: bodySm(context, isArabic: isArabic),
      labelLarge: button(context, isArabic: isArabic),
      labelMedium: label(context, isArabic: isArabic),
      labelSmall: bodyXs(context, isArabic: isArabic),
    );
  }
}
