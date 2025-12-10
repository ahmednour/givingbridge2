import 'package:flutter/material.dart';
import '../../core/theme/premium_design_tokens.dart';
import '../../core/theme/premium_typography.dart';

/// Premium Stat Card Component
/// Glassmorphic card for displaying statistics on hero section
class PremiumStatCard extends StatefulWidget {
  final String value;
  final String label;
  final IconData? icon;
  final PremiumStatCardVariant variant;

  const PremiumStatCard({
    Key? key,
    required this.value,
    required this.label,
    this.icon,
    this.variant = PremiumStatCardVariant.glass,
  }) : super(key: key);

  @override
  State<PremiumStatCard> createState() => _PremiumStatCardState();
}

class _PremiumStatCardState extends State<PremiumStatCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isArabic = PremiumTypography.isArabicLocale(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: PremiumDesignTokens.durationMedium,
        curve: PremiumDesignTokens.curveCustom,
        transform: Matrix4.identity()..translate(0.0, _isHovered ? -4.0 : 0.0),
        child: Container(
          padding: const EdgeInsets.all(PremiumDesignTokens.space6),
          decoration: _getDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon (optional)
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: PremiumDesignTokens.iconSizeLarge,
                  color: PremiumDesignTokens.white.withValues(alpha: 0.9),
                ),
                const SizedBox(height: PremiumDesignTokens.space2),
              ],

              // Value
              Text(
                widget.value,
                style:
                    PremiumTypography.h2(context, isArabic: isArabic).copyWith(
                  fontSize: 32,
                  color: PremiumDesignTokens.white,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: PremiumDesignTokens.space2),

              // Label
              Text(
                widget.label,
                style: PremiumTypography.bodySm(context, isArabic: isArabic)
                    .copyWith(
                  color: PremiumDesignTokens.white.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _getDecoration() {
    switch (widget.variant) {
      case PremiumStatCardVariant.glass:
        return BoxDecoration(
          color: PremiumDesignTokens.white.withValues(alpha: 0.15),
          border: Border.all(
            color: PremiumDesignTokens.white.withValues(alpha: 0.2),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusXl),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: PremiumDesignTokens.black.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ]
              : null,
        );

      case PremiumStatCardVariant.solid:
        return BoxDecoration(
          color: PremiumDesignTokens.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusXl),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: PremiumDesignTokens.black.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ]
              : null,
        );

      case PremiumStatCardVariant.gradient:
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              PremiumDesignTokens.white.withValues(alpha: 0.2),
              PremiumDesignTokens.white.withValues(alpha: 0.1),
            ],
          ),
          border: Border.all(
            color: PremiumDesignTokens.white.withValues(alpha: 0.3),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusXl),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: PremiumDesignTokens.black.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ]
              : null,
        );
    }
  }
}

/// Stat card variant styles
enum PremiumStatCardVariant {
  glass, // Glassmorphism effect
  solid, // Solid background
  gradient, // Gradient background
}

/// Premium Stats Row
/// Horizontal layout for multiple stat cards
class PremiumStatsRow extends StatelessWidget {
  final List<StatData> stats;
  final PremiumStatCardVariant variant;

  const PremiumStatsRow({
    Key? key,
    required this.stats,
    this.variant = PremiumStatCardVariant.glass,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: stats.map((stat) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: PremiumDesignTokens.space3,
            ),
            child: PremiumStatCard(
              value: stat.value,
              label: stat.label,
              icon: stat.icon,
              variant: variant,
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Premium Stats Grid
/// Grid layout for multiple stat cards
class PremiumStatsGrid extends StatelessWidget {
  final List<StatData> stats;
  final PremiumStatCardVariant variant;
  final int columns;

  const PremiumStatsGrid({
    Key? key,
    required this.stats,
    this.variant = PremiumStatCardVariant.glass,
    this.columns = 3,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: PremiumDesignTokens.statsCardGap,
        mainAxisSpacing: PremiumDesignTokens.statsCardGap,
        childAspectRatio: 1.2,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final stat = stats[index];
        return PremiumStatCard(
          value: stat.value,
          label: stat.label,
          icon: stat.icon,
          variant: variant,
        );
      },
    );
  }
}

/// Stat data model
class StatData {
  final String value;
  final String label;
  final IconData? icon;

  const StatData({
    required this.value,
    required this.label,
    this.icon,
  });
}
