import 'package:flutter/material.dart';

enum DoctorTab {
  home('Home', Icons.home_outlined),
  patients('Patients', Icons.people_outline_rounded),
  appointments('Appointments', Icons.calendar_month_outlined),
  chat('Chat', Icons.chat_bubble_outline_rounded),
  more('More', Icons.grid_view_rounded);

  const DoctorTab(this.label, this.icon);

  final String label;
  final IconData icon;
}
