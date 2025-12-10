import 'package:flutter/material.dart';
import '../../core/theme/premium_design_tokens.dart';
import '../../core/theme/premium_typography.dart';

/// Premium Language Switcher Component
/// Rounded pill design with smooth transitions
class PremiumLanguageSwitcher extends StatefulWidget {
  final String currentLanguage;
  final Function(String) onLanguageChanged;
  final List<LanguageOption> languages;

  const PremiumLanguageSwitcher({
    Key? key,
    required this.currentLanguage,
    required this.onLanguageChanged,
    this.languages = const [
      LanguageOption(code: 'en', label: 'EN', icon: '🇬🇧'),
      LanguageOption(code: 'ar', label: 'عربي', icon: '🇸🇦'),
    ],
  }) : super(key: key);

  @override
  State<PremiumLanguageSwitcher> createState() =>
      _PremiumLanguageSwitcherState();
}

class _PremiumLanguageSwitcherState extends State<PremiumLanguageSwitcher> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: PremiumDesignTokens.durationNormal,
        curve: PremiumDesignTokens.curveSmooth,
        decoration: BoxDecoration(
          color: PremiumDesignTokens.getSurfaceColor(context),
          border: Border.all(
            color: _isHovered
                ? PremiumDesignTokens.primary300
                : PremiumDesignTokens.getBorderColor(context),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusFull),
          boxShadow: _isHovered
              ? PremiumDesignTokens.shadowMd
              : PremiumDesignTokens.shadowSm,
        ),
        child: Padding(
          padding: const EdgeInsets.all(PremiumDesignTokens.space1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: widget.languages.map((language) {
              final isSelected = widget.currentLanguage == language.code;
              return _LanguageButton(
                language: language,
                isSelected: isSelected,
                onTap: () => widget.onLanguageChanged(language.code),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _LanguageButton extends StatefulWidget {
  final LanguageOption language;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_LanguageButton> createState() => _LanguageButtonState();
}

class _LanguageButtonState extends State<_LanguageButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = widget.language.code == 'ar';

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: PremiumDesignTokens.durationNormal,
          curve: PremiumDesignTokens.curveSmooth,
          padding: const EdgeInsets.symmetric(
            horizontal: PremiumDesignTokens.space4,
            vertical: PremiumDesignTokens.space2,
          ),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? PremiumDesignTokens.primary500
                : (_isHovered
                    ? PremiumDesignTokens.gray100
                    : Colors.transparent),
            borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusFull),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.language.icon != null) ...[
                Text(
                  widget.language.icon!,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(width: PremiumDesignTokens.space2),
              ],
              Text(
                widget.language.label,
                style: PremiumTypography.label(context, isArabic: isArabic)
                    .copyWith(
                  color: widget.isSelected
                      ? PremiumDesignTokens.white
                      : PremiumDesignTokens.getTextColor(context,
                          secondary: true),
                  fontWeight:
                      widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Language option model
class LanguageOption {
  final String code;
  final String label;
  final String? icon;

  const LanguageOption({
    required this.code,
    required this.label,
    this.icon,
  });
}
