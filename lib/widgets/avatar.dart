import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Round photo of a person, or their initials when there is none.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.initials,
    this.photoPath,
    this.size = 44,
  });

  final String initials;
  final String? photoPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Text(
        initials,
        textScaler: TextScaler.noScaling,
        style: AppText.button.copyWith(fontSize: size * 0.32),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.mint, width: 2),
        ),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.accentLight, AppColors.primary],
          ),
        ),
        child: switch (photoPath) {
          null => fallback,
          final path => Image.file(
            File(path),
            fit: BoxFit.cover,
            cacheWidth: 400,
            errorBuilder: (_, _, _) => fallback,
          ),
        },
      ),
    );
  }
}
