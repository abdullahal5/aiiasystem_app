import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class InitialsTile extends StatelessWidget {
  const InitialsTile(this.initials, {super.key});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.mint,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          initials,
          textScaler: TextScaler.noScaling,
          style: AppText.smallStrong,
        ),
      ),
    );
  }
}
