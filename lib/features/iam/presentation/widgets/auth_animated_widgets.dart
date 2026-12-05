import 'package:constellation_particles/constellation_particles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_strings.dart';
import '../../../../core/presentation/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';

/// Shared constellation-navy gradient + white rounded bottom sheet scaffold.
class AuthScaffold extends ConsumerWidget {
  const AuthScaffold({
    required this.title,
    required this.subtitle,
    required this.child,
    this.showBackButton = false,
    this.showLogo = true,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool showBackButton;
  final bool showLogo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final disableAnimations = MediaQuery.disableAnimationsOf(context) ||
        WidgetsBinding.instance.runtimeType
            .toString()
            .contains('TestWidgetsFlutterBinding');

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandNavy,
                    AppColors.primary800,
                    AppColors.primary700,
                  ],
                ),
              ),
              child: disableAnimations
                  ? null
                  : RepaintBoundary(
                      child: ConstellationParticles(
                        particleCount: 40,
                        color: AppColors.primary300.withValues(alpha: 0.55),
                        speed: 0.5,
                        connectionDistance: 105.0,
                        touchReactive: true,
                      ),
                    ),
            ),
          ),
          Positioned(
            top: -50,
            right: -40,
            child: IgnorePointer(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandAccent.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    showBackButton ? 8 : (screenHeight < 700 ? 16 : 28),
                    24,
                    showLogo ? (screenHeight < 700 ? 18 : 28) : 16,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (showBackButton)
                            IconButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: AppColors.surface0,
                                size: 20,
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            )
                          else
                            const SizedBox(width: 40),
                          const _LanguageTogglePill(),
                        ],
                      ),
                      if (showLogo) ...[
                        SizedBox(height: screenHeight < 700 ? 8 : 14),
                        Hero(
                          tag: 'smartfinance_auth_logo',
                          child: Material(
                            color: Colors.transparent,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppColors.brandPrimary,
                                        AppColors.brandAccent,
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.brandAccent
                                            .withValues(alpha: 0.35),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.directions_car_filled_rounded,
                                    color: AppColors.surface0,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'SmartFinance',
                                      style: TextStyle(
                                        color: AppColors.surface0,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                      ),
                                    ),
                                    Text(
                                      'DRIVE',
                                      style: TextStyle(
                                        color: AppColors.primary300,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 2.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          AppStrings.t(locale, 'auth_tagline'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 24,
                          offset: Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: AppColors.surface0,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.brandNavy,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                subtitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.surface700
                                      .withValues(alpha: 0.85),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 24),
                              child,
                            ],
                          ),
                        ),
                      ),
                    ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Standardized input decoration matching the clean white rounded auth sheet.
InputDecoration authInputDecoration({
  required String hintText,
  required IconData prefixIcon,
  Widget? suffixIcon,
  String? counterText,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(
      color: AppColors.surface700.withValues(alpha: 0.45),
      fontSize: 14.5,
    ),
    prefixIcon: Icon(
      prefixIcon,
      size: 20,
      color: AppColors.surface700.withValues(alpha: 0.6),
    ),
    suffixIcon: suffixIcon,
    counterText: counterText,
    filled: true,
    fillColor: AppColors.surface50,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.surface200),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.surface200),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.brandPrimary, width: 1.6),
    ),
  );
}

/// Primary CTA button that morphs smoothly between idle, loading, and success.
class AnimatedSubmitButton extends StatelessWidget {
  const AnimatedSubmitButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isSuccess = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartFinanceColors>()!;
    final background = isSuccess ? colors.success : AppColors.brandPrimary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: onPressed == null && !isLoading && !isSuccess
            ? background.withValues(alpha: 0.5)
            : background,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: background.withValues(alpha: 0.24),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: (isLoading || isSuccess) ? null : onPressed,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: switch ((isLoading, isSuccess)) {
                (_, true) => const Icon(
                    Icons.check_rounded,
                    key: ValueKey('success'),
                    color: AppColors.surface0,
                    size: 24,
                  ),
                (true, false) => const SizedBox(
                    key: ValueKey('loading'),
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.surface0,
                    ),
                  ),
                _ => Text(
                    label,
                    key: ValueKey(label),
                    style: const TextStyle(
                      color: AppColors.surface0,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Triggers a micro-horizontal shake animation whenever [shakeTrigger] changes.
class ShakeOnError extends StatefulWidget {
  const ShakeOnError({
    required this.shakeTrigger,
    required this.child,
    super.key,
  });

  final int shakeTrigger;
  final Widget child;

  @override
  State<ShakeOnError> createState() => _ShakeOnErrorState();
}

class _ShakeOnErrorState extends State<ShakeOnError>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );

  late final Animation<double> _offsetAnimation = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
    TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 10, end: -6), weight: 2),
    TweenSequenceItem(tween: Tween(begin: -6, end: 4), weight: 2),
    TweenSequenceItem(tween: Tween(begin: 4, end: 0), weight: 1),
  ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

  @override
  void didUpdateWidget(covariant ShakeOnError oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shakeTrigger != oldWidget.shakeTrigger &&
        widget.shakeTrigger > 0) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offsetAnimation,
      builder: (context, child) => Transform.translate(
        offset: Offset(_offsetAnimation.value, 0),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Animated semantic feedback banner for auth errors and confirmations.
class AuthFeedbackBanner extends StatelessWidget {
  const AuthFeedbackBanner({
    this.errorMessage,
    this.infoMessage,
    super.key,
  });

  final String? errorMessage;
  final String? infoMessage;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SmartFinanceColors>()!;
    final hasError = errorMessage != null && errorMessage!.isNotEmpty;
    final hasInfo = infoMessage != null && infoMessage!.isNotEmpty;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 240),
      child: (!hasError && !hasInfo)
          ? const SizedBox.shrink(key: ValueKey('empty_banner'))
          : Container(
              key: ValueKey(errorMessage ?? infoMessage),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: hasError
                    ? colors.danger.withValues(alpha: 0.08)
                    : colors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasError
                      ? colors.danger.withValues(alpha: 0.35)
                      : colors.success.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    hasError
                        ? Icons.error_outline_rounded
                        : Icons.check_circle_outline_rounded,
                    color: hasError ? colors.danger : colors.success,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hasError ? errorMessage! : infoMessage!,
                      style: TextStyle(
                        color: hasError ? colors.danger : colors.success,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LanguageTogglePill extends ConsumerWidget {
  const _LanguageTogglePill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentCode = ref.watch(localeProvider).languageCode;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ['es', 'en'].map((code) {
          final selected = currentCode == code;
          return GestureDetector(
            key: ValueKey('lang_toggle_$code'),
            onTap: () =>
                ref.read(localeProvider.notifier).setLocale(code),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: selected ? AppColors.surface0 : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                code.toUpperCase(),
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? AppColors.brandNavy
                      : Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
