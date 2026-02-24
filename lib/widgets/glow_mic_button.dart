import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'voice_glow_animation.dart';

class GlowMicButton extends StatelessWidget {
  const GlowMicButton({
    super.key,
    required this.isListening,
    required this.onPressed,
  });

  final bool isListening;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return VoiceGlowAnimation(
      isActive: isListening,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppTheme.indigoGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.indigoGlow.withOpacity( 0.4),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          elevation: 0,
          backgroundColor: Colors.transparent,
          onPressed: onPressed,
          child: Icon(
            isListening ? Icons.graphic_eq_rounded : Icons.mic_rounded,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }
}
