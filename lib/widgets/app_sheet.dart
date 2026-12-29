import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'square_icon_button.dart';

/// Bottom sheet frame that stays above the keyboard.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  String? eyebrow,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.background,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: eyebrow == null
                  ? Text(title, style: AppText.fieldValue)
                  : Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              Text(
                                eyebrow.toUpperCase(),
                                style: AppText.eyebrow,
                              ),
                              Text(title, style: AppText.title),
                            ],
                          ),
                        ),
                        SquareIconButton(
                          icon: Icons.close_rounded,
                          tooltip: 'Close',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
            ),
            Flexible(child: builder(context)),
          ],
        ),
      ),
    ),
  );
}
