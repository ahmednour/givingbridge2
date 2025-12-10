import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/theme/premium_design_tokens.dart';
import '../core/theme/premium_typography.dart';
import '../widgets/premium/premium_input_field.dart';
import '../widgets/premium/premium_button.dart';
import '../widgets/premium/premium_language_switcher.dart';
import '../widgets/premium/premium_role_card.dart';
import '../widgets/premium/premium_animations.dart';
import '../widgets/premium/hero_variants.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../l10n/app_localizations.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';

/// Premium Login Screen Enhanced
/// Complete implementation with all animations and interactions
class PremiumLoginScreenEnhanced extends StatefulWidget {
  final PremiumHeroVariant heroVariant;

  const PremiumLoginScreenEnhanced({
    Key? key,
    this.heroVariant = PremiumHeroVariant.minimalPremium,
  }) : super(key: key);

  @override
  State<PremiumLoginScreenEnhanced> createState() =>
      _PremiumLoginScreenEnhancedState();
}

class _PremiumLoginScreenEnhancedState
    extends State<PremiumLoginScreenEnhanced> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _isLoading = false;
  String? _errorMessage;
  bool _shakeError = false;
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    // Setup keyboard shortcuts
    _setupKeyboardShortcuts();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _setupKeyboardShortcuts() {
    // Ctrl/Cmd + Enter to submit
    // Will be handled in RawKeyboardListener
  }

  Future<void> _handleLogin() async {
    // Reset error state
    setState(() {
      _errorMessage = null;
      _shakeError = false;
    });

    if (!_formKey.currentState!.validate()) {
      setState(() {
        _shakeError = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      if (success) {
        // Show success animation
        setState(() {
          _showSuccess = true;
        });

        // Wait for animation then navigate
        await Future.delayed(const Duration(milliseconds: 1500));

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const DashboardScreen()),
          );
        }
      } else {
        setState(() {
          _errorMessage = authProvider.errorMessage;
          _shakeError = true;
        });
      }
    }
  }

  void _navigateToRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  String? _validateEmail(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.requiredField;
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return l10n.invalidEmail;
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty) {
      return l10n.requiredField;
    }
    if (value.length < 8) {
      return l10n.passwordMustBeAtLeast8Characters;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = PremiumDesignTokens.isDesktop(context);
    final isMobile = PremiumDesignTokens.isMobile(context);

    return RawKeyboardListener(
      focusNode: FocusNode(),
      onKey: (event) {
        // Ctrl/Cmd + Enter to submit
        if (event is RawKeyDownEvent) {
          final isCtrlPressed = event.isControlPressed || event.isMetaPressed;
          final isEnter = event.logicalKey == LogicalKeyboardKey.enter ||
              event.logicalKey == LogicalKeyboardKey.numpadEnter;

          if (isCtrlPressed && isEnter && !_isLoading) {
            _handleLogin();
          }
        }
      },
      child: Scaffold(
        backgroundColor: PremiumDesignTokens.getBackgroundColor(context),
        body: Stack(
          children: [
            // Main content
            if (isDesktop)
              Row(
                children: [
                  // Left side - Login form (40%)
                  Expanded(
                    flex: 4,
                    child: _buildLoginFormSection(context),
                  ),
                  // Right side - Hero section (60%)
                  Expanded(
                    flex: 6,
                    child: _buildHeroSection(context),
                  ),
                ],
              )
            else
              // Mobile/Tablet: Stack hero on top, form below
              SingleChildScrollView(
                child: Column(
                  children: [
                    // Hero section (compact)
                    SizedBox(
                      height: isMobile ? 300 : 400,
                      child: _buildHeroSection(context),
                    ),
                    // Login form
                    _buildLoginFormSection(context),
                  ],
                ),
              ),

            // Language switcher (top-right)
            _buildLanguageSwitcher(context),

            // Success overlay
            if (_showSuccess)
              Positioned.fill(
                child: Container(
                  color: PremiumDesignTokens.black.withValues(alpha: 0.5),
                  child: const Center(
                    child: SuccessCheckmark(size: 80),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageSwitcher(BuildContext context) {
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isArabic = localeProvider.isArabic;

    return Positioned(
      top: PremiumDesignTokens.space6,
      right: isArabic ? null : PremiumDesignTokens.space6,
      left: isArabic ? PremiumDesignTokens.space6 : null,
      child: FadeSlideAnimation(
        delay: const Duration(milliseconds: 800),
        begin: const Offset(0.3, 0),
        child: PremiumLanguageSwitcher(
          currentLanguage: localeProvider.locale.languageCode,
          onLanguageChanged: (lang) {
            localeProvider.setLocale(Locale(lang));
          },
        ),
      ),
    );
  }

  Widget _buildLoginFormSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDesktop = PremiumDesignTokens.isDesktop(context);
    final isArabic = PremiumTypography.isArabicLocale(context);

    return Container(
      color: PremiumDesignTokens.getSurfaceColor(context),
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            PremiumDesignTokens.getLoginCardPadding(context),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo/Icon (mobile only)
                  if (!isDesktop) ...[
                    FadeSlideAnimation(
                      delay: const Duration(milliseconds: 100),
                      child: Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            gradient: PremiumDesignTokens.gradientButton,
                            borderRadius: BorderRadius.circular(
                              PremiumDesignTokens.radiusXl,
                            ),
                            boxShadow: PremiumDesignTokens.shadowPrimary,
                          ),
                          child: const Icon(
                            Icons.favorite,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: PremiumDesignTokens.space6),
                  ],

                  // Title
                  FadeSlideAnimation(
                    delay: Duration(milliseconds: isDesktop ? 100 : 200),
                    child: Text(
                      l10n.welcomeBack,
                      style: PremiumTypography.h3(context, isArabic: isArabic),
                      textAlign: isDesktop ? TextAlign.start : TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.space2),

                  // Subtitle
                  FadeSlideAnimation(
                    delay: Duration(milliseconds: isDesktop ? 200 : 300),
                    child: Text(
                      '${l10n.signIn} to continue',
                      style: PremiumTypography.bodyBase(context,
                              isArabic: isArabic)
                          .copyWith(
                        color: PremiumDesignTokens.getTextColor(context,
                            secondary: true),
                      ),
                      textAlign: isDesktop ? TextAlign.start : TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.space8),

                  // Error message with shake
                  if (_errorMessage != null) ...[
                    ShakeAnimation(
                      trigger: _shakeError,
                      child: FadeInAnimation(
                        duration: const Duration(milliseconds: 300),
                        child: Container(
                          padding:
                              const EdgeInsets.all(PremiumDesignTokens.space3),
                          decoration: BoxDecoration(
                            color: PremiumDesignTokens.error
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              PremiumDesignTokens.radiusMd,
                            ),
                            border: Border.all(
                              color: PremiumDesignTokens.error
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: PremiumDesignTokens.error,
                                size: PremiumDesignTokens.iconSizeSmall,
                              ),
                              const SizedBox(width: PremiumDesignTokens.space2),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: PremiumTypography.bodySm(context,
                                          isArabic: isArabic)
                                      .copyWith(
                                    color: PremiumDesignTokens.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: PremiumDesignTokens.space5),
                  ],

                  // Email input
                  FadeSlideAnimation(
                    delay: Duration(milliseconds: isDesktop ? 300 : 400),
                    child: PremiumInputField(
                      label: l10n.email,
                      hint: l10n.enterYourEmail,
                      controller: _emailController,
                      focusNode: _emailFocusNode,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email_outlined),
                      validator: _validateEmail,
                      onSubmitted: (_) => _passwordFocusNode.requestFocus(),
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.inputFieldGap),

                  // Password input
                  FadeSlideAnimation(
                    delay: Duration(milliseconds: isDesktop ? 400 : 500),
                    child: PremiumInputField(
                      label: l10n.password,
                      hint: l10n.enterYourPassword,
                      controller: _passwordController,
                      focusNode: _passwordFocusNode,
                      obscureText: true,
                      prefixIcon: const Icon(Icons.lock_outline),
                      validator: _validatePassword,
                      onSubmitted: (_) => _handleLogin(),
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.buttonMarginTop),

                  // Login button
                  FadeSlideAnimation(
                    delay: Duration(milliseconds: isDesktop ? 500 : 600),
                    child: PremiumButton(
                      text: l10n.signIn,
                      icon: Icons.login,
                      variant: PremiumButtonVariant.primary,
                      size: PremiumButtonSize.large,
                      fullWidth: true,
                      isLoading: _isLoading,
                      onPressed: _handleLogin,
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.space5),

                  // Quick login buttons (demo)
                  FadeInAnimation(
                    delay: Duration(milliseconds: isDesktop ? 600 : 700),
                    child: Wrap(
                      spacing: PremiumDesignTokens.space2,
                      runSpacing: PremiumDesignTokens.space2,
                      alignment: WrapAlignment.center,
                      children: [
                        PremiumButton(
                          text: l10n.demoDonor,
                          variant: PremiumButtonVariant.ghost,
                          size: PremiumButtonSize.small,
                          onPressed: () {
                            _emailController.text = 'demo@example.com';
                            _passwordController.text = 'Demo1234';
                            _handleLogin();
                          },
                        ),
                        PremiumButton(
                          text: l10n.demoAdmin,
                          variant: PremiumButtonVariant.ghost,
                          size: PremiumButtonSize.small,
                          onPressed: () {
                            _emailController.text = 'admin@givingbridge.com';
                            _passwordController.text = 'Admin1234';
                            _handleLogin();
                          },
                        ),
                        PremiumButton(
                          text: l10n.demoReceiver,
                          variant: PremiumButtonVariant.ghost,
                          size: PremiumButtonSize.small,
                          onPressed: () {
                            _emailController.text = 'receiver@example.com';
                            _passwordController.text = 'Receive1234';
                            _handleLogin();
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.space8),

                  // Divider
                  FadeInAnimation(
                    delay: Duration(milliseconds: isDesktop ? 700 : 800),
                    child: Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: PremiumDesignTokens.getBorderColor(context),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: PremiumDesignTokens.space4,
                          ),
                          child: Text(
                            'OR',
                            style: PremiumTypography.bodySm(context,
                                    isArabic: isArabic)
                                .copyWith(
                              color: PremiumDesignTokens.getTextColor(context,
                                  secondary: true),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: PremiumDesignTokens.getBorderColor(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.space6),

                  // Role selection
                  FadeSlideAnimation(
                    delay: Duration(milliseconds: isDesktop ? 800 : 900),
                    child: Column(
                      children: [
                        Text(
                          'Quick Access',
                          style: PremiumTypography.label(context,
                                  isArabic: isArabic)
                              .copyWith(
                            color: PremiumDesignTokens.getTextColor(context,
                                secondary: true),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: PremiumDesignTokens.space4),
                        PremiumRoleGrid(
                          roles: [
                            RoleOption(
                              value: 'donor',
                              label: l10n.donor,
                              icon: Icons.favorite,
                            ),
                            RoleOption(
                              value: 'receiver',
                              label: l10n.receiver,
                              icon: Icons.handshake,
                            ),
                          ],
                          columns: 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PremiumDesignTokens.space8),

                  // Create account link
                  FadeInAnimation(
                    delay: Duration(milliseconds: isDesktop ? 900 : 1000),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${l10n.dontHaveAccount} ',
                          style: PremiumTypography.bodySm(context,
                              isArabic: isArabic),
                        ),
                        GestureDetector(
                          onTap: _navigateToRegister,
                          child: Text(
                            l10n.signUp,
                            style: PremiumTypography.bodySm(context,
                                    isArabic: isArabic)
                                .copyWith(
                              color: PremiumDesignTokens.primary600,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    switch (widget.heroVariant) {
      case PremiumHeroVariant.minimalPremium:
        return const MinimalPremiumHero();
      case PremiumHeroVariant.gradientShapes:
        return const GradientShapesHero();
      case PremiumHeroVariant.glassDepth:
        return const GlassDepthHero();
    }
  }
}

/// Hero Variant Enum
enum PremiumHeroVariant {
  minimalPremium, // Variant A: Clean, soft shadows
  gradientShapes, // Variant B: Modern gradient blobs
  glassDepth, // Variant C: Glassmorphism
}
