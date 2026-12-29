import 'package:flutter/material.dart';

import '../../models/protocol.dart';
import '../../models/compound.dart';
import '../../state/app_scope.dart';
import '../../state/protocol_store.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_link.dart';
import '../../widgets/icon_tile.dart';
import '../../widgets/status_pill.dart';
import '../navigation.dart';

/// A protocol with its vial level, or its next dose when it has no vial.
class ProtocolCard extends StatelessWidget {
  const ProtocolCard({super.key, required this.protocol, this.onTap});

  final Protocol protocol;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final status = services.protocols.vialStatus(protocol);
    final next = services.protocols.nextDose(protocol: protocol);
    final name = protocol.compound.name;
    final vial = protocol.vial;
    return AppCard(
      radius: 20,
      elevated: true,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          IconTile(
            icon: vial == null
                ? Icons.edit_outlined
                : Icons.medication_outlined,
            size: 52,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Text(
                        vial == null ? name : '$name · Vial ${vial.number}',
                        style: AppText.cardTitle,
                      ),
                    ),
                    if (status != null)
                      StatusPill(
                        label: '${(status.fractionLeft * 100).round()}% left',
                      ),
                  ],
                ),
                if (status != null) _VialLevel(status: status),
                Text(
                  next == null
                      ? 'No more doses scheduled'
                      : 'Next: ${next.dose.label}, '
                            '${formatRelativeDay(next.time, services.now())}',
                  style: AppText.small,
                ),
                if (status != null && protocol.form == SupplyForm.powder)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppLink(
                      label: 'Reconstitution helper →',
                      style: AppText.smallStrong,
                      onTap: () => openReconstitutionHelper(context, protocol),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VialLevel extends StatelessWidget {
  const _VialLevel({required this.status});

  final VialStatus status;

  @override
  Widget build(BuildContext context) {
    final until = status.lastsUntil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        LinearProgressIndicator(
          value: status.fractionLeft,
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
          color: AppColors.primary,
          backgroundColor: AppColors.control,
        ),
        if (status.dosesLeft == 0)
          Text(
            'Not enough left for a full dose',
            style: AppText.smallStrong.copyWith(color: AppColors.warning),
          )
        else
          Text.rich(
            TextSpan(
              text:
                  '${status.dosesLeft} of ${status.dosesPerVial} doses '
                  'remaining',
              style: AppText.smallStrong.copyWith(color: AppColors.ink),
              children: [
                if (until != null)
                  TextSpan(
                    text: '  ·  through ${formatMonthDay(until)}',
                    style: AppText.small,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
