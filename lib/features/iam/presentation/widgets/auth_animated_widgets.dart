import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Clean light-first editorial fintech header with a [Hero] brand emblem.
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
    final isDark = theme.brightness == Brightness.dark;

    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          24,
          MediaQuery.paddingOf(context).top + 16,
          24,
          20,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [AppColors.surface900, AppColors.surface950]
                : [AppColors.primary50, AppColors.surface50],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (showBackButton) ...[
                  IconButton(
                    onPressed: onBack ?? () => Navigator.of(context).pop(),
                    style: IconButton.styleFrom(
                      backgroundColor: isDark
                          ? AppColors.surface800
                          : AppColors.surface0,
                      foregroundColor:
                          isDark ? AppColors.surface0 : AppColors.brandNavy,
                      side: BorderSide(
                        color: isDark
                            ? AppColors.surface700
                            : AppColors.surface200,
                      ),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded, size: 20),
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
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.brandNavy,
                            AppColors.brandPrimary,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.brandPrimary.withValues(alpha: 0.22),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.directions_car_filled_rounded,
                        color: AppColors.surface0,
                        size: 22,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SmartFinance',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'DRIVE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.brandAccent,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.primary200 : AppColors.surface700,
                height: 1.4,
              ),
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
      height: 54,
      decoration: BoxDecoration(
        color: onPressed == null && !isLoading && !isSuccess
            ? background.withValues(alpha: 0.5)
            : background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: background.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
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
                borderRadius: BorderRadius.circular(14),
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
