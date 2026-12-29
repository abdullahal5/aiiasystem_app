import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_message.dart';
import '../../widgets/avatar.dart';
import '../../widgets/square_icon_button.dart';
import '../../widgets/status_pill.dart';
import '../navigation.dart';
import '../protocol/protocol_card.dart';
import 'dashboard.dart';
import 'first_protocol_card.dart';
import 'home_actions.dart';
import 'home_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HomeTab _tab = HomeTab.home;
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // Keeps the countdown and "today" current.
    _clock = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([
              services.session,
              services.protocols,
              services.checkIns,
            ]),
            builder: (context, _) => switch (_tab) {
              HomeTab.home => _HomeTabBody(services: services),
              HomeTab.protocols => _ProtocolsTab(services: services),
              _ => _ComingSoon(tab: _tab),
            },
          ),
        ),
        bottomNavigationBar: HomeNavBar(
          current: _tab,
          onSelected: (tab) => setState(() => _tab = tab),
          onQuickAdd: () => showQuickAdd(context),
        ),
      ),
    );
  }
}

class _HomeTabBody extends StatelessWidget {
  const _HomeTabBody({required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
          child: _Header(services: services),
        ),
        Expanded(
          child: services.protocols.protocols.isEmpty
              ? _FirstProtocol(services: services)
              : Dashboard(services: services),
        ),
      ],
    );
  }
}

class _FirstProtocol extends StatelessWidget {
  const _FirstProtocol({required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: FirstProtocolCard(
          onCreate: () => openProtocolSetup(navigator),
          onCalculator: () => openCalculator(navigator, services.now()),
        ),
      ),
    );
  }
}

class _ProtocolsTab extends StatelessWidget {
  const _ProtocolsTab({required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final protocols = services.protocols.protocols;
    if (protocols.isEmpty) return _FirstProtocol(services: services);
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      children: [
        Text('Your protocols', style: AppText.headline),
        const SizedBox(height: 18),
        for (final protocol in protocols)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ProtocolCard(
              protocol: protocol,
              onTap: () => openProtocolDetails(context, protocol),
            ),
          ),
        const SizedBox(height: 8),
        AppButton(
          label: 'New protocol',
          icon: Icons.add_rounded,
          showArrow: false,
          outlined: true,
          onPressed: () => openProtocolSetup(Navigator.of(context)),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.services});

  final AppServices services;

  @override
  Widget build(BuildContext context) {
    final profile = services.session.profile;
    final name = profile?.shortName ?? '';
    // Someone who just finished onboarding is not "back" yet.
    final greeting = services.session.intake == null
        ? 'Welcome back'
        : 'Welcome';
    final streak = services.protocols.streakWeeks;
    return Row(
      children: [
        Avatar(initials: profile?.initials ?? ''),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  name.isEmpty ? greeting : '$greeting, $name',
                  style: AppText.title,
                ),
              ),
              if (streak > 0)
                StatusPill(
                  label: '$streak-week streak',
                  icon: Icons.trending_up_rounded,
                  color: AppColors.success,
                  background: AppColors.successSurface,
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SquareIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          onPressed: () => showNotReady(context, 'Notifications'),
        ),
      ],
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.tab});

  final HomeTab tab;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Icon(tab.icon, size: 32, color: AppColors.primary),
          Text(tab.label, style: AppText.title),
          Text('Coming soon', style: AppText.body),
        ],
      ),
    );
  }
}
