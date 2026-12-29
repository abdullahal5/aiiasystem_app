import 'dart:io';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'dashed_border.dart';

/// Empty photo slot, or the chosen photo with its label.
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.label,
    required this.path,
    required this.onTap,
  });

  final String label;
  final String? path;
  final VoidCallback onTap;

  static const _radius = 20.0;

  @override
  Widget build(BuildContext context) {
    final photo = path;
    return Semantics(
      button: true,
      label: photo == null ? 'Add $label photo' : 'Change $label photo',
      excludeSemantics: true,
      onTap: onTap,
      child: DashedBorder(
        color: AppColors.infoBorder,
        radius: _radius,
        child: Material(
          color: AppColors.infoSurface,
          borderRadius: BorderRadius.circular(_radius),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: photo == null ? _empty() : _filled(photo),
          ),
        ),
      ),
    );
  }

  Widget _empty() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const Icon(Icons.add_a_photo_outlined, color: AppColors.muted),
      const SizedBox(height: 6),
      Text(label, style: AppText.caption),
    ],
  );

  Widget _filled(String photo) => Stack(
    fit: StackFit.expand,
    children: [
      Image.file(
        File(photo),
        fit: BoxFit.cover,
        cacheWidth: 600,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.broken_image_outlined, color: AppColors.muted),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: double.infinity,
          color: AppColors.night.withValues(alpha: 0.6),
          padding: const EdgeInsets.all(8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.surface),
          ),
        ),
      ),
    ],
  );
}
