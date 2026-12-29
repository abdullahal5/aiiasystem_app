import 'package:flutter/material.dart';

import '../../models/protocol.dart';
import '../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/check_card.dart';
import '../../widgets/summary_row.dart';

/// Returns true once the patient confirms every value.
Future<bool> showReviewSheet(BuildContext context, Protocol protocol) async =>
    await showAppSheet<bool>(
      context,
      eyebrow: 'Final review',
      title: 'Confirm your protocol',
      builder: (_) => _Review(protocol: protocol),
    ) ??
    false;

class _Review extends StatefulWidget {
  const _Review({required this.protocol});

  final Protocol protocol;

  @override
  State<_Review> createState() => _ReviewState();
}

class _ReviewState extends State<_Review> {
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
      child: Column(
        spacing: 8,
        children: [
          for (final (label, value) in widget.protocol.summary)
            SummaryRow(label: label, value: value),
          const SizedBox(height: 4),
          CheckCard(
            checked: _confirmed,
            onChanged: (value) => setState(() => _confirmed = value),
            child: Text(
              'I have confirmed these values with my healthcare provider.',
              style: AppText.cardBody.copyWith(color: AppColors.ink),
            ),
          ),
          const SizedBox(height: 4),
          AppButton(
            label: 'Save & activate protocol',
            showArrow: false,
            onPressed: _confirmed || AppScope.of(context).tourMode
                ? () => Navigator.of(context).pop(true)
                : null,
          ),
        ],
      ),
    );
  }
}
