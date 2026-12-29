import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_scope.dart';
import '../../widgets/app_nav_bar.dart';
import 'doctor_tab.dart';
import 'tabs/appointments_tab.dart';
import 'tabs/chat_tab.dart';
import 'tabs/doctor_home_tab.dart';
import 'tabs/more_tab.dart';
import 'tabs/patients_tab.dart';

/// The doctor's main screen with its tabs.
class DoctorShell extends StatefulWidget {
  const DoctorShell({super.key});

  @override
  State<DoctorShell> createState() => _DoctorShellState();
}

class _DoctorShellState extends State<DoctorShell> {
  DoctorTab _tab = DoctorTab.home;
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // Keeps the greeting and "today" current.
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
    final doctor = services.doctor;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          services.session,
          doctor.account,
          doctor.patients,
          doctor.appointments,
          doctor.chats,
        ]),
        builder: (context, _) => Scaffold(
          body: SafeArea(
            bottom: false,
            child: switch (_tab) {
              DoctorTab.home => DoctorHomeTab(
                services: services,
                onOpenTab: (tab) => setState(() => _tab = tab),
              ),
              DoctorTab.patients => PatientsTab(services: services),
              DoctorTab.appointments => AppointmentsTab(services: services),
              DoctorTab.chat => ChatTab(services: services),
              DoctorTab.more => MoreTab(services: services),
            },
          ),
          bottomNavigationBar: AppNavBar(
            items: [
              for (final tab in DoctorTab.values)
                NavItem(
                  tab.label,
                  tab.icon,
                  badge: tab == DoctorTab.chat && doctor.chats.hasUnread,
                ),
            ],
            index: _tab.index,
            onSelected: (index) =>
                setState(() => _tab = DoctorTab.values[index]),
          ),
        ),
      ),
    );
  }
}
