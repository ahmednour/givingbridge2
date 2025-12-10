import 'package:flutter/material.dart';

/// Premium Design Tokens - Phase 1: Foundation
/// Enhanced design system for the login page redesign
/// Based on Apple, Stripe, and Linear design principles
class PremiumDesignTokens {
  // ========== ENHANCED COLOR PALETTE ==========

  /// Primary Blue Scale (9 shades)
  static const Color primary50 = Color(0xFFEFF6FF);
  static const Color primary100 = Color(0xFFDBEAFE);
  static const Color primary200 = Color(0xFFBFDBFE);
  static const Color primary300 = Color(0xFF93C5FD);
  static const Color primary400 = Color(0xFF60A5FA);
  static const Color primary500 = Color(0xFF3B82F6); // Main brand blue
  static const Color primary600 = Color(0xFF2563EB); // Darker blue
  static const Color primary700 = Color(0xFF1D4ED8);
  static const Color primary800 = Color(0xFF1E40AF);
  static const Color primary900 = Color(0xFF1E3A8A); // Deepest blue

  /// Accent Colors (Hope & Charity theme)
  static const Color accentTeal = Color(0xFF06B6D4); // Hope & freshness
  static const Color accentPurple = Color(0xFF8B5CF6); // Premium touch
  static const Color accentRose = Color(0xFFF43F5E); // Heart/charity

  /// Neutral Scale (Enhanced)
  static const Color white = Color(0xFFFFFFFF);
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);
  static const Color black = Color(0xFF000000);

  /// Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // ========== GRADIENT DEFINITIONS ==========

  /// Hero Gradients (3 variants)
  static const LinearGradient gradientHero1 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
  );

  static const LinearGradient gradientHero2 = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary500, primary600, primary800],
    stops: [0.0, 0.5, 1.0],
  );

  static LinearGradient gradientHero3 = RadialGradient(
    center: Alignment.topRight,
    radius: 1.5,
    colors: [primary400, primary500, primary800],
    stops: const [0.0, 0.5, 1.0],
  ) as LinearGradient;

  /// Button Gradients
  static const LinearGradient gradientButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary500, primary600],
  );

  static const LinearGradient gradientButtonHover = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary600, primary800],
  );

  /// Subtle Background Gradient
  static const LinearGradient gradientSubtle = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [white, gray50],
  );

  // ========== SPACING SYSTEM (8px base) ==========

  static const double space1 = 4.0; // 0.25rem
  static const double space2 = 8.0; // 0.5rem
  static const double space3 = 12.0; // 0.75rem
  static const double space4 = 16.0; // 1rem
  static const double space5 = 20.0; // 1.25rem
  static const double space6 = 24.0; // 1.5rem
  static const double space8 = 32.0; // 2rem
  static const double space10 = 40.0; // 2.5rem
  static const double space12 = 48.0; // 3rem
  static const double space16 = 64.0; // 4rem
  static const double space20 = 80.0; // 5rem
  static const double space24 = 96.0; // 6rem

  /// Component-specific spacing
  static const double loginCardPaddingDesktop = 48.0;
  static const double loginCardPaddingTablet = 32.0;
  static const double loginCardPaddingMobile = 24.0;
  static const double inputFieldGap = 20.0;
  static const double buttonMarginTop = 32.0;
  static const double sectionGap = 40.0;
  static const double statsCardGap = 24.0;

  // ========== BORDER RADIUS ==========

  static const double radiusSm = 6.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 12.0;
  static const double radiusXl = 16.0;
  static const double radius2xl = 24.0;
  static const double radiusFull = 9999.0;

  // ========== SHADOWS & DEPTH ==========

  /// Elevation Levels
  static List<BoxShadow> get shadowXs => [
        BoxShadow(
          color: black.withValues(alpha: 0.05),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get shadowSm => [
        BoxShadow(
          color: black.withValues(alpha: 0.1),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: black.withValues(alpha: 0.1),
          blurRadius: 2,
          offset: const Offset(0, -1),
        ),
      ];

  static List<BoxShadow> get shadowMd => [
        BoxShadow(
          color: black.withValues(alpha: 0.1),
          blurRadius: 6,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: black.withValues(alpha: 0.1),
          blurRadius: 4,
          offset: const Offset(0, -2),
        ),
      ];

  static List<BoxShadow> get shadowLg => [
        BoxShadow(
          color: black.withValues(alpha: 0.1),
          blurRadius: 15,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: black.withValues(alpha: 0.1),
          blurRadius: 6,
          offset: const Offset(0, -4),
        ),
      ];

  static List<BoxShadow> get shadowXl => [
        BoxShadow(
          color: black.withValues(alpha: 0.1),
          blurRadius: 25,
          offset: const Offset(0, 20),
        ),
        BoxShadow(
          color: black.withValues(alpha: 0.1),
          blurRadius: 10,
          offset: const Offset(0, -6),
        ),
      ];

  static List<BoxShadow> get shadow2xl => [
        BoxShadow(
          color: black.withValues(alpha: 0.25),
          blurRadius: 50,
          offset: const Offset(0, 25),
        ),
      ];

  /// Colored Shadows (for emphasis)
  static List<BoxShadow> get shadowPrimary => [
        BoxShadow(
          color: primary500.withValues(alpha: 0.3),
          blurRadius: 25,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get shadowPrimaryLg => [
        BoxShadow(
          color: primary500.withValues(alpha: 0.4),
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
      ];

  /// Inner Shadow
  static List<BoxShadow> get shadowInner => [
        BoxShadow(
          color: black.withValues(alpha: 0.05),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ];

  // ========== RESPONSIVE BREAKPOINTS ==========

  static const double breakpointSm = 640.0; // Small devices
  static const double breakpointMd = 768.0; // Tablets
  static const double breakpointLg = 1024.0; // Laptops
  static const double breakpointXl = 1280.0; // Desktops
  static const double breakpoint2xl = 1536.0; // Large screens

  /// Responsive helpers
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < breakpointMd;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= breakpointMd && width < breakpointLg;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= breakpointLg;
  }

  /// Get responsive padding
  static double getLoginCardPadding(BuildContext context) {
    if (isMobile(context)) return loginCardPaddingMobile;
    if (isTablet(context)) return loginCardPaddingTablet;
    return loginCardPaddingDesktop;
  }

  // ========== GRID SYSTEM ==========

  static const double maxContainerWidth = 1440.0;
  static const int gridColumns = 12;
  static const double gridGutter = 32.0;
  static const double gridMarginDesktop = 64.0;
  static const double gridMarginMobile = 24.0;

  // ========== ANIMATION DURATIONS ==========

  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 400);
  static const Duration durationSlower = Duration(milliseconds: 600);

  // ========== ANIMATION CURVES ==========

  static const Curve curveDefault = Curves.easeInOut;
  static const Curve curveEaseOut = Curves.easeOut;
  static const Curve curveEaseIn = Curves.easeIn;
  static const Curve curveSmooth = Curves.easeInOutCubic;

  // Custom cubic bezier curve (0.4, 0, 0.2, 1)
  static const Curve curveCustom = Cubic(0.4, 0, 0.2, 1);

  // ========== TOUCH TARGETS & SIZES ==========

  static const double minTouchTarget = 48.0;
  static const double inputHeight = 48.0;
  static const double buttonHeight = 52.0;
  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;

  // ========== OPACITY VALUES ==========

  static const double opacityDisabled = 0.4;
  static const double opacityHover = 0.8;
  static const double opacityPressed = 0.6;
  static const double opacitySubtle = 0.1;
  static const double opacityMedium = 0.5;

  // ========== Z-INDEX LAYERS ==========

  static const int zIndexBase = 0;
  static const int zIndexDropdown = 10;
  static const int zIndexSticky = 20;
  static const int zIndexFixed = 30;
  static const int zIndexModalBackdrop = 40;
  static const int zIndexModal = 50;
  static const int zIndexPopover = 60;
  static const int zIndexTooltip = 70;

  // ========== HELPER METHODS ==========

  /// Get text color based on theme
  static Color getTextColor(BuildContext context, {bool secondary = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (secondary) {
      return isDark ? gray400 : gray600;
    }
    return isDark ? white : gray900;
  }

  /// Get surface color based on theme
  static Color getSurfaceColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? gray800 : white;
  }

  /// Get border color based on theme
  static Color getBorderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? gray700 : gray300;
  }

  /// Get background color based on theme
  static Color getBackgroundColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? gray900 : gray50;
  }

  /// Create focus ring decoration
  static BoxDecoration getFocusDecoration({
    Color? borderColor,
    double borderWidth = 1.5,
    double borderRadius = radiusMd,
  }) {
    return BoxDecoration(
      border: Border.all(
        color: borderColor ?? primary500,
        width: borderWidth,
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: (borderColor ?? primary500).withValues(alpha: 0.1),
          blurRadius: 0,
          spreadRadius: 3,
        ),
      ],
    );
  }

  /// Create glassmorphism effect
  static BoxDecoration getGlassDecoration({
    double opacity = 0.12,
    double blur = 40.0,
    double borderOpacity = 0.25,
    double borderRadius = radius2xl,
  }) {
    return BoxDecoration(
      color: white.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: white.withValues(alpha: borderOpacity),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: black.withValues(alpha: 0.37),
          blurRadius: 32,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
