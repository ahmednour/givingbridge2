import 'package:flutter/material.dart';
import '../../core/theme/premium_design_tokens.dart';
import '../../core/theme/premium_typography.dart';

/// Premium Input Field Component
/// Enhanced text input with focus glow, hover states, and smooth animations
class PremiumInputField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final bool enabled;
  final int? maxLines;
  final String? errorText;
  final FocusNode? focusNode;

  const PremiumInputField({
    Key? key,
    this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.maxLines = 1,
    this.errorText,
    this.focusNode,
  }) : super(key: key);

  @override
  State<PremiumInputField> createState() => _PremiumInputFieldState();
}

class _PremiumInputFieldState extends State<PremiumInputField> {
  late FocusNode _focusNode;
  bool _isFocused = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _focusNode = widget.focusNode ?? FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      _focusNode.dispose();
    } else {
      _focusNode.removeListener(_onFocusChange);
    }
    super.dispose();
  }

  void _onFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = PremiumTypography.isArabicLocale(context);
    final hasError = widget.errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Label
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style:
                PremiumTypography.label(context, isArabic: isArabic).copyWith(
              color: PremiumDesignTokens.getTextColor(context, secondary: true),
            ),
          ),
          const SizedBox(height: PremiumDesignTokens.space2),
        ],

        // Input Field
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: AnimatedContainer(
            duration: PremiumDesignTokens.durationNormal,
            curve: PremiumDesignTokens.curveSmooth,
            decoration: BoxDecoration(
              color: widget.enabled
                  ? PremiumDesignTokens.getSurfaceColor(context)
                  : PremiumDesignTokens.gray50,
              borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusMd),
              border: Border.all(
                color: _getBorderColor(context, hasError),
                width: _isFocused ? 1.5 : 1.5,
              ),
              boxShadow: _isFocused
                  ? [
                      BoxShadow(
                        color: (hasError
                                ? PremiumDesignTokens.error
                                : PremiumDesignTokens.primary500)
                            .withValues(alpha: 0.1),
                        blurRadius: 0,
                        spreadRadius: 3,
                      ),
                    ]
                  : null,
            ),
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              keyboardType: widget.keyboardType,
              obscureText: widget.obscureText,
              enabled: widget.enabled,
              maxLines: widget.maxLines,
              validator: widget.validator,
              onChanged: widget.onChanged,
              onFieldSubmitted: widget.onSubmitted,
              style: PremiumTypography.bodyBase(context, isArabic: isArabic),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle:
                    PremiumTypography.bodyBase(context, isArabic: isArabic)
                        .copyWith(
                  color: PremiumDesignTokens.gray400,
                ),
                prefixIcon: widget.prefixIcon != null
                    ? Padding(
                        padding: EdgeInsets.only(
                          left: isArabic ? 0 : PremiumDesignTokens.space4,
                          right: isArabic ? PremiumDesignTokens.space4 : 0,
                        ),
                        child: IconTheme(
                          data: IconThemeData(
                            color: _isFocused
                                ? PremiumDesignTokens.primary500
                                : PremiumDesignTokens.gray400,
                            size: PremiumDesignTokens.iconSizeSmall,
                          ),
                          child: widget.prefixIcon!,
                        ),
                      )
                    : null,
                suffixIcon: widget.suffixIcon != null
                    ? Padding(
                        padding: EdgeInsets.only(
                          left: isArabic ? PremiumDesignTokens.space4 : 0,
                          right: isArabic ? 0 : PremiumDesignTokens.space4,
                        ),
                        child: IconTheme(
                          data: IconThemeData(
                            color: PremiumDesignTokens.gray400,
                            size: PremiumDesignTokens.iconSizeSmall,
                          ),
                          child: widget.suffixIcon!,
                        ),
                      )
                    : null,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: PremiumDesignTokens.space4,
                  vertical: PremiumDesignTokens.space3,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
              ),
            ),
          ),
        ),

        // Error Text
        if (hasError) ...[
          const SizedBox(height: PremiumDesignTokens.space2),
          Row(
            children: [
              Icon(
                Icons.error_outline,
                size: PremiumDesignTokens.iconSizeSmall - 4,
                color: PremiumDesignTokens.error,
              ),
              const SizedBox(width: PremiumDesignTokens.space1),
              Expanded(
                child: Text(
                  widget.errorText!,
                  style: PremiumTypography.bodyXs(context, isArabic: isArabic)
                      .copyWith(
                    color: PremiumDesignTokens.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Color _getBorderColor(BuildContext context, bool hasError) {
    if (!widget.enabled) {
      return PremiumDesignTokens.gray200;
    }
    if (hasError) {
      return PremiumDesignTokens.error;
    }
    if (_isFocused) {
      return PremiumDesignTokens.primary500;
    }
    if (_isHovered) {
      return PremiumDesignTokens.gray400;
    }
    return PremiumDesignTokens.gray300;
  }
}
