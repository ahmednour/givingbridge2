import 'package:flutter/material.dart';
import '../../core/theme/premium_design_tokens.dart';
import '../../core/theme/premium_typography.dart';
import '../../l10n/app_localizations.dart';
import 'premium_stat_card.dart';

/// Variant A: Minimal Premium
/// Clean, spacious, soft shadows. Apple-inspired minimalism
class MinimalPremiumHero extends StatelessWidget {
  const MinimalPremiumHero({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = PremiumTypography.isArabicLocale(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            PremiumDesignTokens.primary500,
            PremiumDesignTokens.primary600,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Subtle radial highlight
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 600,
              height: 600,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    PremiumDesignTokens.white.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.7],
                ),
              ),
            ),
          ),

          // Content
          Center(
            child: Padding(
              padding: const EdgeInsets.all(PremiumDesignTokens.space16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon container
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: PremiumDesignTokens.white,
                      borderRadius: BorderRadius.circular(
                        PremiumDesignTokens.radius2xl,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              PremiumDesignTokens.black.withValues(alpha: 0.2),
                          blurRadius: 40,
                          offset: const Offset(0, 20),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite,
                      size: 64,
                      color: PremiumDesignTokens.primary500,
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.space8),

                  // Title
                  Text(
                    l10n.appTitle,
                    style: PremiumTypography.h1(context, isArabic: isArabic)
                        .copyWith(
                      color: PremiumDesignTokens.white,
                      fontSize: 48,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: PremiumDesignTokens.space4),

                  // Subtitle
                  Text(
                    l10n.connectHeartsShareHope,
                    style: PremiumTypography.bodyLg(context, isArabic: isArabic)
                        .copyWith(
                      color: PremiumDesignTokens.white.withValues(alpha: 0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: PremiumDesignTokens.space12),

                  // Stats
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: PremiumStatsRow(
                      stats: [
                        StatData(
                          value: '10,000+',
                          label: l10n.donations,
                        ),
                        StatData(
                          value: '5,000+',
                          label: l10n.users,
                        ),
                        StatData(
                          value: '50+',
                          label: l10n.cities,
                        ),
                      ],
                      variant: PremiumStatCardVariant.glass,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Variant B: Gradient + Shapes
/// Modern gradient blobs, floating shapes, dynamic feel
class GradientShapesHero extends StatefulWidget {
  const GradientShapesHero({Key? key}) : super(key: key);

  @override
  State<GradientShapesHero> createState() => _GradientShapesHeroState();
}

class _GradientShapesHeroState extends State<GradientShapesHero>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = PremiumTypography.isArabicLocale(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667EEA),
            Color(0xFF764BA2),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Floating Blob 1
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Positioned(
                top: -100 + (30 * _controller.value),
                right: -100 + (30 * _controller.value),
                child: Container(
                  width: 500,
                  height: 500,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        PremiumDesignTokens.primary400.withValues(alpha: 0.4),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.7],
                    ),
                  ),
                ),
              );
            },
          ),

          // Floating Blob 2
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Positioned(
                bottom: -150 - (30 * _controller.value),
                left: -150 - (30 * _controller.value),
                child: Container(
                  width: 600,
                  height: 600,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        PremiumDesignTokens.accentPurple.withValues(alpha: 0.3),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.7],
                    ),
                  ),
                ),
              );
            },
          ),

          // Decorative shapes
          Positioned(
            top: 100,
            left: 50,
            child: _RotatingShape(
              controller: _controller,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: PremiumDesignTokens.white.withValues(alpha: 0.2),
                    width: 2,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 100,
            right: 80,
            child: _RotatingShape(
              controller: _controller,
              reverse: true,
              child: Transform.rotate(
                angle: 0.785398, // 45 degrees
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      PremiumDesignTokens.radius2xl,
                    ),
                    border: Border.all(
                      color: PremiumDesignTokens.white.withValues(alpha: 0.15),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          Center(
            child: Padding(
              padding: const EdgeInsets.all(PremiumDesignTokens.space16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon with glow
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glow effect
                      Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              PremiumDesignTokens.white.withValues(alpha: 0.3),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.7],
                          ),
                        ),
                      ),
                      // Icon container
                      Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: PremiumDesignTokens.white,
                          borderRadius: BorderRadius.circular(
                            PremiumDesignTokens.radius2xl + 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: PremiumDesignTokens.black
                                  .withValues(alpha: 0.3),
                              blurRadius: 50,
                              offset: const Offset(0, 25),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite,
                          size: 72,
                          color: Color(0xFF667EEA),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: PremiumDesignTokens.space10),

                  // Title
                  Text(
                    l10n.appTitle,
                    style: PremiumTypography.h1(context, isArabic: isArabic)
                        .copyWith(
                      color: PremiumDesignTokens.white,
                      fontSize: 48,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: PremiumDesignTokens.space4),

                  // Subtitle
                  Text(
                    l10n.connectHeartsShareHope,
                    style: PremiumTypography.bodyLg(context, isArabic: isArabic)
                        .copyWith(
                      color: PremiumDesignTokens.white.withValues(alpha: 0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: PremiumDesignTokens.space12),

                  // Stats with gradient border
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: PremiumStatsRow(
                      stats: [
                        StatData(
                          value: '10,000+',
                          label: l10n.donations,
                        ),
                        StatData(
                          value: '5,000+',
                          label: l10n.users,
                        ),
                        StatData(
                          value: '50+',
                          label: l10n.cities,
                        ),
                      ],
                      variant: PremiumStatCardVariant.gradient,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rotating shape widget for animations
class _RotatingShape extends StatelessWidget {
  final AnimationController controller;
  final Widget child;
  final bool reverse;

  const _RotatingShape({
    required this.controller,
    required this.child,
    this.reverse = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Transform.rotate(
          angle: (reverse ? -1 : 1) * controller.value * 2 * 3.14159,
          child: child,
        );
      },
    );
  }
}

/// Variant C: Glass + Depth
/// Glassmorphism hero card, layered depth, premium feel
class GlassDepthHero extends StatelessWidget {
  const GlassDepthHero({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = PremiumTypography.isArabicLocale(context);

    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.5,
          colors: const [
            PremiumDesignTokens.primary400,
            PremiumDesignTokens.primary500,
            PremiumDesignTokens.primary800,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Mesh gradient background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.topRight,
                  radius: 1.0,
                  colors: [
                    PremiumDesignTokens.primary400.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.bottomLeft,
                  radius: 1.0,
                  colors: [
                    PremiumDesignTokens.accentPurple.withValues(alpha: 0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Glass card
          Center(
            child: Padding(
              padding: const EdgeInsets.all(PremiumDesignTokens.space16),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 640),
                padding: const EdgeInsets.symmetric(
                  horizontal: PremiumDesignTokens.space12,
                  vertical: PremiumDesignTokens.space16,
                ),
                decoration: PremiumDesignTokens.getGlassDecoration(
                  opacity: 0.12,
                  blur: 40,
                  borderOpacity: 0.25,
                  borderRadius: PremiumDesignTokens.radius2xl + 8,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Layered icon
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer layer
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                PremiumDesignTokens.white
                                    .withValues(alpha: 0.3),
                                PremiumDesignTokens.white
                                    .withValues(alpha: 0.1),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(
                              PremiumDesignTokens.radius2xl + 8,
                            ),
                            border: Border.all(
                              color: PremiumDesignTokens.white
                                  .withValues(alpha: 0.3),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: PremiumDesignTokens.black
                                    .withValues(alpha: 0.3),
                                blurRadius: 60,
                                offset: const Offset(0, 30),
                              ),
                            ],
                          ),
                        ),
                        // Inner white layer
                        Container(
                          width: 144,
                          height: 144,
                          decoration: BoxDecoration(
                            color: PremiumDesignTokens.white,
                            borderRadius: BorderRadius.circular(
                              PremiumDesignTokens.radius2xl,
                            ),
                          ),
                          child: Icon(
                            Icons.favorite,
                            size: 72,
                            color: PremiumDesignTokens.primary600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: PremiumDesignTokens.space10),

                    // Title
                    Text(
                      l10n.appTitle,
                      style: PremiumTypography.h1(context, isArabic: isArabic)
                          .copyWith(
                        color: PremiumDesignTokens.white,
                        fontSize: 48,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: PremiumDesignTokens.space4),

                    // Subtitle
                    Text(
                      l10n.connectHeartsShareHope,
                      style:
                          PremiumTypography.bodyLg(context, isArabic: isArabic)
                              .copyWith(
                        color: PremiumDesignTokens.white.withValues(alpha: 0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: PremiumDesignTokens.space12),

                    // Stats with depth
                    PremiumStatsRow(
                      stats: [
                        StatData(
                          value: '10,000+',
                          label: l10n.donations,
                        ),
                        StatData(
                          value: '5,000+',
                          label: l10n.users,
                        ),
                        StatData(
                          value: '50+',
                          label: l10n.cities,
                        ),
                      ],
                      variant: PremiumStatCardVariant.glass,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
