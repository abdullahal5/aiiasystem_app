import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/protocol.dart';
import '../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/dates.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_link.dart';
import '../../widgets/screen_heading.dart';
import 'protocol_details_screen.dart';

class ProtocolReadyScreen extends StatelessWidget {
  const ProtocolReadyScreen({super.key, required this.protocol});

  final Protocol protocol;

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final next = services.protocols.nextDose(protocol: protocol);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary,
                      border: Border.all(color: AppColors.control, width: 12),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 38,
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(height: 18),
                  ScreenHeading(
                    eyebrow: 'Protocol active',
                    title: '${protocol.compound.name} is ready',
                    description: protocol.vial == null
                        ? 'Your schedule is set.'
                        : 'Your schedule and vial estimate are set.',
                    centered: true,
                  ),
                  const SizedBox(height: 24),
                  if (next != null)
                    _Detail(
                      icon: Icons.calendar_today_outlined,
                      label: 'Next dose',
                      value:
                          '${formatRelativeDay(next.time, services.now())} · '
                          '${formatTime(next.time.hour, next.time.minute)}',
                    ),
                  const SizedBox(height: 8),
                  _Detail(
                    icon: Icons.medication_outlined,
                    label: 'Protocol',
                    value:
                        '${protocol.plan.summary} · '
                        '${protocol.schedule.frequency!.label}',
                  ),
                  const SizedBox(height: 22),
                  AppButton(
                    label: 'View protocol',
                    showArrow: false,
                    elevated: true,
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ProtocolDetailsScreen(protocolId: protocol.id),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  AppLink(
                    label: 'Go to Home',
                    style: AppText.link,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        spacing: 12,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.small),
                Text(value, style: AppText.fieldValueSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
