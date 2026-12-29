import 'package:flutter/material.dart';

import '../../widgets/app_nav_bar.dart';

enum HomeTab {
  home('Home', Icons.home_outlined),
  protocols('Protocols', Icons.medication_outlined),
  progress('Progress', Icons.trending_up_rounded),
  library('Library', Icons.menu_book_outlined);

  const HomeTab(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The patient's tabs with Quick Add in the middle.
class HomeNavBar extends StatelessWidget {
  const HomeNavBar({
    super.key,
    required this.current,
    required this.onSelected,
    required this.onQuickAdd,
  });

  final HomeTab current;
  final ValueChanged<HomeTab> onSelected;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) => AppNavBar(
    items: [for (final tab in HomeTab.values) NavItem(tab.label, tab.icon)],
    index: current.index,
    onSelected: (index) => onSelected(HomeTab.values[index]),
    action: const NavItem('Quick Add', Icons.add_rounded),
    onAction: onQuickAdd,
  );
}
