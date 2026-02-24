import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class VoiceGlowAnimation extends StatefulWidget {
  const VoiceGlowAnimation({
    super.key,
    required this.isActive,
    required this.child,
  });

  final bool isActive;
  final Widget child;

  @override
  State<VoiceGlowAnimation> createState() => _VoiceGlowAnimationState();
}

class _VoiceGlowAnimationState extends State<VoiceGlowAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant VoiceGlowAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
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
      animation: _controller,
      builder: (_, __) {
        final pulse = widget.isActive ? 0.6 + (_controller.value * 0.4) : 0.2;
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.indigoGlow.withOpacity( pulse),
                blurRadius: widget.isActive ? 26 : 14,
                spreadRadius: widget.isActive ? 4 : 1,
              ),
            ],
          ),
          child: widget.child,
        );
      },
    );
  }
}
