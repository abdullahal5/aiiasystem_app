import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_link.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/screen_top_bar.dart';
import '../../widgets/summary_row.dart';
import 'protocol_card.dart';

class ProtocolDetailsScreen extends StatelessWidget {
  const ProtocolDetailsScreen({super.key, required this.protocolId});

  final String protocolId;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context).protocols;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) {
              final protocol = store.byId(protocolId);
              if (protocol == null) return const SizedBox();
              final name = protocol.compound.name;
              return Column(
                children: [
                  ScreenTopBar(title: name, subtitle: 'Active protocol'),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                      children: [
                        ProtocolCard(protocol: protocol),
                        const SizedBox(height: 16),
                        for (final (label, value) in protocol.summary)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: SummaryRow(label: label, value: value),
                          ),
                        const SizedBox(height: 8),
                        const InfoBanner.calculationSupport(),
                        const SizedBox(height: 12),
                        Center(
                          child: AppLink(
                            label: 'Stop protocol',
                            style: AppText.link.copyWith(
                              color: AppColors.danger,
                            ),
                            onTap: () async {
                              final navigator = Navigator.of(context);
                              final stop = await showConfirmDialog(
                                context,
                                title: 'Stop $name?',
                                message:
                                    'This removes its schedule and dose '
                                    'history. Talk to your clinician before '
                                    'stopping treatment.',
                                confirmLabel: 'Stop protocol',
                                cancelLabel: 'Keep it',
                                destructive: true,
                              );
                              if (!stop) return;
                              navigator.pop();
                              store.remove(protocol);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
