import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Dark gradient card for the most important information on a screen.
class DarkPanel extends StatelessWidget {
  const DarkPanel({
    super.key,
    required this.child,
    this.glow = Alignment.bottomRight,
  });

  final Widget child;

  /// Corner that fades to teal.
  final Alignment glow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: -glow,
          end: glow,
          stops: const [0, 0.45, 1],
          colors: const [AppColors.night, Color(0xFF123440), AppColors.primary],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    );
  }
}
