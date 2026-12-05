import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Unified dark-navy SmartFinance Drive curved gradient header.
class SfPageHeader extends StatelessWidget {
  const SfPageHeader({
    required this.title,
    this.subtitle,
    this.badgeLabel,
    this.showBackButton = false,
    this.onBackPressed,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final String? badgeLabel;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandNavy, AppColors.primary800],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Row(
            children: [
              if (showBackButton) ...[
                IconButton(
                  onPressed: onBackPressed ?? () => Navigator.of(context).pop(),
                  padding: const EdgeInsets.all(6),
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.surface0,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.surface0,
                        letterSpacing: -0.3,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.primary200,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (actions.isNotEmpty) ...[
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      actions[i],
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Layout wrapper that smoothly collapses [header] when scrolling down and
/// reveals it when scrolling up, maximizing vertical reading space.
class SfCollapsibleHeaderBody extends StatefulWidget {
  const SfCollapsibleHeaderBody({
    required this.header,
    required this.body,
    super.key,
  });

  final Widget header;
  final Widget body;

  @override
  State<SfCollapsibleHeaderBody> createState() =>
      _SfCollapsibleHeaderBodyState();
}

class _SfCollapsibleHeaderBodyState extends State<SfCollapsibleHeaderBody> {
  final ValueNotifier<bool> _headerVisibleNotifier = ValueNotifier<bool>(true);
  double _accumulatedDelta = 0;

  @override
  void dispose() {
    _headerVisibleNotifier.dispose();
    super.dispose();
  }

  bool _handleScrollNotification(ScrollUpdateNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    final metrics = notification.metrics;
    final delta = notification.scrollDelta ?? 0;
    if (delta == 0) return false;

    if (metrics.pixels <= 16) {
      if (!_headerVisibleNotifier.value) {
        _headerVisibleNotifier.value = true;
      }
      _accumulatedDelta = 0;
      return false;
    }

    if (metrics.pixels >= metrics.maxScrollExtent) {
      return false;
    }

    if ((delta > 0 && _accumulatedDelta < 0) ||
        (delta < 0 && _accumulatedDelta > 0)) {
      _accumulatedDelta = 0;
    }
    _accumulatedDelta += delta;

    if (_accumulatedDelta > 18 && _headerVisibleNotifier.value) {
      _headerVisibleNotifier.value = false;
      _accumulatedDelta = 0;
    } else if (_accumulatedDelta < -12 && !_headerVisibleNotifier.value) {
      _headerVisibleNotifier.value = true;
      _accumulatedDelta = 0;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: _headerVisibleNotifier,
          builder: (context, visible, child) {
            return ClipRect(
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                heightFactor: visible ? 1.0 : 0.0,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  opacity: visible ? 1.0 : 0.0,
                  child: child,
                ),
              ),
            );
          },
          child: widget.header,
        ),
        Expanded(
          child: ValueListenableBuilder<bool>(
            valueListenable: _headerVisibleNotifier,
            builder: (context, visible, child) {
              return SafeArea(
                top: !visible,
                bottom: false,
                child: child!,
              );
            },
            child: NotificationListener<ScrollUpdateNotification>(
              onNotification: _handleScrollNotification,
              child: widget.body,
            ),
          ),
        ),
      ],
    );
  }
}
