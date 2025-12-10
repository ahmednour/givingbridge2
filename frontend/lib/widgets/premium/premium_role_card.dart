import 'package:flutter/material.dart';
import '../../core/theme/premium_design_tokens.dart';
import '../../core/theme/premium_typography.dart';

/// Premium Role Card Component
/// Interactive card for role selection with hover and active states
class PremiumRoleCard extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool isActive;
  final VoidCallback? onTap;

  const PremiumRoleCard({
    Key? key,
    required this.label,
    this.icon,
    this.isActive = false,
    this.onTap,
  }) : super(key: key);

  @override
  State<PremiumRoleCard> createState() => _PremiumRoleCardState();
}

class _PremiumRoleCardState extends State<PremiumRoleCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = PremiumTypography.isArabicLocale(context);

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
            vertical: PremiumDesignTokens.space3,
          ),
          decoration: BoxDecoration(
            color: _getBackgroundColor(context),
            border: Border.all(
              color: _getBorderColor(context),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusMd),
            boxShadow: widget.isActive ? PremiumDesignTokens.shadowSm : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null && !isArabic) ...[
                Icon(
                  widget.icon,
                  size: PremiumDesignTokens.iconSizeSmall,
                  color: _getTextColor(context),
                ),
                const SizedBox(width: PremiumDesignTokens.space2),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  style: PremiumTypography.bodySm(context, isArabic: isArabic)
                      .copyWith(
                    color: _getTextColor(context),
                    fontWeight:
                        widget.isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (widget.icon != null && isArabic) ...[
                const SizedBox(width: PremiumDesignTokens.space2),
                Icon(
                  widget.icon,
                  size: PremiumDesignTokens.iconSizeSmall,
                  color: _getTextColor(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor(BuildContext context) {
    if (widget.isActive) {
      return PremiumDesignTokens.primary500;
    }
    if (_isHovered) {
      return PremiumDesignTokens.primary50;
    }
    return PremiumDesignTokens.gray50;
  }

  Color _getBorderColor(BuildContext context) {
    if (widget.isActive) {
      return PremiumDesignTokens.primary600;
    }
    if (_isHovered) {
      return PremiumDesignTokens.primary300;
    }
    return PremiumDesignTokens.gray200;
  }

  Color _getTextColor(BuildContext context) {
    if (widget.isActive) {
      return PremiumDesignTokens.white;
    }
    if (_isHovered) {
      return PremiumDesignTokens.primary700;
    }
    return PremiumDesignTokens.gray700;
  }
}

/// Premium Role Grid
/// Grid layout for multiple role cards
class PremiumRoleGrid extends StatelessWidget {
  final List<RoleOption> roles;
  final String? selectedRole;
  final Function(String)? onRoleSelected;
  final int columns;

  const PremiumRoleGrid({
    Key? key,
    required this.roles,
    this.selectedRole,
    this.onRoleSelected,
    this.columns = 2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: PremiumDesignTokens.space3,
        mainAxisSpacing: PremiumDesignTokens.space3,
        childAspectRatio: 2.5,
      ),
      itemCount: roles.length,
      itemBuilder: (context, index) {
        final role = roles[index];
        return PremiumRoleCard(
          label: role.label,
          icon: role.icon,
          isActive: selectedRole == role.value,
          onTap: () => onRoleSelected?.call(role.value),
        );
      },
    );
  }
}

/// Role option model
class RoleOption {
  final String value;
  final String label;
  final IconData? icon;

  const RoleOption({
    required this.value,
    required this.label,
    this.icon,
  });
}
