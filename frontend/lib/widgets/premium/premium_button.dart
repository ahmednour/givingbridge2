import 'package:flutter/material.dart';
import '../../core/theme/premium_design_tokens.dart';
import '../../core/theme/premium_typography.dart';

/// Premium Button Component
/// Enhanced button with gradient, ripple effect, and smooth animations
class PremiumButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool fullWidth;
  final IconData? icon;
  final PremiumButtonVariant variant;
  final PremiumButtonSize size;

  const PremiumButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.fullWidth = false,
    this.icon,
    this.variant = PremiumButtonVariant.primary,
    this.size = PremiumButtonSize.medium,
  }) : super(key: key);

  @override
  State<PremiumButton> createState() => _PremiumButtonState();
}

class _PremiumButtonState extends State<PremiumButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _rippleController;
  late Animation<double> _rippleAnimation;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rippleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _rippleController,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.onPressed != null && !widget.isLoading) {
      _rippleController.forward(from: 0);
      widget.onPressed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = PremiumTypography.isArabicLocale(context);
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: _handleTap,
        child: AnimatedContainer(
          duration: PremiumDesignTokens.durationMedium,
          curve: PremiumDesignTokens.curveCustom,
          width: widget.fullWidth ? double.infinity : null,
          height: _getHeight(),
          decoration: _getDecoration(context, isEnabled),
          transform: Matrix4.identity()
            ..translate(
                0.0,
                _isPressed && isEnabled
                    ? 0.0
                    : (_isHovered && isEnabled ? -1.0 : 0.0)),
          child: Material(
            color: Colors.transparent,
            child: Stack(
              children: [
                // Ripple effect
                if (_rippleAnimation.value > 0)
                  AnimatedBuilder(
                    animation: _rippleAnimation,
                    builder: (context, child) {
                      return Positioned.fill(
                        child: Center(
                          child: Container(
                            width: 300 * _rippleAnimation.value,
                            height: 300 * _rippleAnimation.value,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(
                                alpha: 0.3 * (1 - _rippleAnimation.value),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                // Button content
                Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _getHorizontalPadding(),
                      vertical: _getVerticalPadding(),
                    ),
                    child: widget.isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _getTextColor(context),
                              ),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (widget.icon != null && !isArabic) ...[
                                Icon(
                                  widget.icon,
                                  size: _getIconSize(),
                                  color: _getTextColor(context),
                                ),
                                const SizedBox(
                                    width: PremiumDesignTokens.space2),
                              ],
                              Text(
                                widget.text,
                                style: _getTextStyle(context, isArabic),
                              ),
                              if (widget.icon != null && isArabic) ...[
                                const SizedBox(
                                    width: PremiumDesignTokens.space2),
                                Icon(
                                  widget.icon,
                                  size: _getIconSize(),
                                  color: _getTextColor(context),
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _getDecoration(BuildContext context, bool isEnabled) {
    switch (widget.variant) {
      case PremiumButtonVariant.primary:
        return BoxDecoration(
          gradient: isEnabled
              ? (_isHovered
                  ? PremiumDesignTokens.gradientButtonHover
                  : PremiumDesignTokens.gradientButton)
              : null,
          color: isEnabled ? null : PremiumDesignTokens.gray300,
          borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusMd),
          boxShadow: isEnabled
              ? (_isHovered
                  ? PremiumDesignTokens.shadowPrimaryLg
                  : PremiumDesignTokens.shadowPrimary)
              : null,
        );

      case PremiumButtonVariant.secondary:
        return BoxDecoration(
          color: isEnabled
              ? (_isHovered
                  ? PremiumDesignTokens.primary50
                  : PremiumDesignTokens.white)
              : PremiumDesignTokens.gray100,
          border: Border.all(
            color: isEnabled
                ? PremiumDesignTokens.primary500
                : PremiumDesignTokens.gray300,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusMd),
          boxShadow:
              _isHovered && isEnabled ? PremiumDesignTokens.shadowSm : null,
        );

      case PremiumButtonVariant.ghost:
        return BoxDecoration(
          color: _isHovered && isEnabled
              ? PremiumDesignTokens.gray100
              : Colors.transparent,
          borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusMd),
        );
    }
  }

  Color _getTextColor(BuildContext context) {
    switch (widget.variant) {
      case PremiumButtonVariant.primary:
        return PremiumDesignTokens.white;
      case PremiumButtonVariant.secondary:
      case PremiumButtonVariant.ghost:
        return widget.onPressed != null
            ? PremiumDesignTokens.primary600
            : PremiumDesignTokens.gray400;
    }
  }

  TextStyle _getTextStyle(BuildContext context, bool isArabic) {
    final baseStyle = widget.size == PremiumButtonSize.small
        ? PremiumTypography.label(context, isArabic: isArabic)
        : PremiumTypography.button(context, isArabic: isArabic);

    return baseStyle.copyWith(
      color: _getTextColor(context),
      fontWeight: FontWeight.w600,
    );
  }

  double _getHeight() {
    switch (widget.size) {
      case PremiumButtonSize.small:
        return 40.0;
      case PremiumButtonSize.medium:
        return PremiumDesignTokens.inputHeight;
      case PremiumButtonSize.large:
        return PremiumDesignTokens.buttonHeight;
    }
  }

  double _getHorizontalPadding() {
    switch (widget.size) {
      case PremiumButtonSize.small:
        return PremiumDesignTokens.space4;
      case PremiumButtonSize.medium:
        return PremiumDesignTokens.space5;
      case PremiumButtonSize.large:
        return PremiumDesignTokens.space6;
    }
  }

  double _getVerticalPadding() {
    switch (widget.size) {
      case PremiumButtonSize.small:
        return PremiumDesignTokens.space2;
      case PremiumButtonSize.medium:
        return PremiumDesignTokens.space3;
      case PremiumButtonSize.large:
        return PremiumDesignTokens.space3 + 2;
    }
  }

  double _getIconSize() {
    switch (widget.size) {
      case PremiumButtonSize.small:
        return 16.0;
      case PremiumButtonSize.medium:
        return PremiumDesignTokens.iconSizeSmall;
      case PremiumButtonSize.large:
        return PremiumDesignTokens.iconSizeMedium;
    }
  }
}

/// Button variant styles
enum PremiumButtonVariant {
  primary, // Gradient with shadow
  secondary, // Outlined
  ghost, // Transparent
}

/// Button sizes
enum PremiumButtonSize {
  small,
  medium,
  large,
}
