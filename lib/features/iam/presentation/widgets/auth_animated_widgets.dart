import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Modern fintech Navy gradient header with a [Hero] brand emblem.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    required this.title,
    required this.subtitle,
    this.showBackButton = false,
    this.onBack,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool showBackButton;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          24,
          MediaQuery.paddingOf(context).top + 20,
          24,
          32,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.brandNavy,
              AppColors.primary800,
              AppColors.primary950,
            ],
          ),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -32,
              top: -28,
              child: Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.brandAccent.withValues(alpha: 0.16),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (showBackButton) ...[
                      IconButton(
                        onPressed: onBack ?? () => Navigator.of(context).pop(),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          foregroundColor: AppColors.surface0,
                        ),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Hero(
                      tag: 'smartfinance_auth_logo',
                      child: Material(
                        color: Colors.transparent,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.brandPrimary,
                                AppColors.brandAccent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.brandAccent.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.directions_car_filled_rounded,
                            color: AppColors.surface0,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'SmartFinance Drive',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: AppColors.surface0,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppColors.surface0,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.primary200,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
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
    final background = isSuccess ? colors.success : colors.brandPrimary;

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
            color: background.withValues(alpha: 0.28),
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
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: switch ((isLoading, isSuccess)) {
                (_, true) => const Icon(
                    Icons.check_rounded,
                    key: ValueKey('success'),
                    color: AppColors.surface0,
                    size: 26,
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
      duration: const Duration(milliseconds: 250),
      child: (!hasError && !hasInfo)
          ? const SizedBox.shrink(key: ValueKey('empty_banner'))
          : Container(
              key: ValueKey(errorMessage ?? infoMessage),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: hasError ? colors.dangerSurface : colors.successSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasError ? colors.danger : colors.success,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    hasError
                        ? Icons.error_outline_rounded
                        : Icons.check_circle_outline_rounded,
                    color: hasError ? colors.danger : colors.success,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hasError ? errorMessage! : infoMessage!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
