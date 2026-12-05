import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Tactile card wrapper that scales down slightly while pressed with haptics.
class SfTactileCard extends StatefulWidget {
  const SfTactileCard({
    required this.child,
    this.onTap,
    this.pressedScale = 0.985,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<SfTactileCard> createState() => _SfTactileCardState();
}

class _SfTactileCardState extends State<SfTactileCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap?.call();
      },
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
