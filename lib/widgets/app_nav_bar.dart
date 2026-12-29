import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class NavItem {
  const NavItem(this.label, this.icon, {this.badge = false});

  final String label;
  final IconData icon;

  /// Shows a dot for something new.
  final bool badge;
}

/// Floating tab bar, optionally with a raised action in the middle.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onSelected,
    this.action,
    this.onAction,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onSelected;
  final NavItem? action;
  final VoidCallback? onAction;

  /// How far the action rises above the bar.
  static const _raise = 14.0;

  @override
  Widget build(BuildContext context) {
    final tabs = [for (var i = 0; i < items.length; i++) _tab(i)];
    if (action case final action?) {
      tabs.insert(
        items.length ~/ 2,
        Expanded(
          child: _RaisedAction(item: action, onTap: onAction),
        ),
      );
    }
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Stack(
        children: [
          Positioned.fill(
            top: action == null ? 0 : _raise,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.1),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: tabs,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(int i) {
    final item = items[i];
    final selected = i == index;
    final color = selected ? AppColors.primary : AppColors.body;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkResponse(
          onTap: () => onSelected(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Badge(
                  isLabelVisible: item.badge,
                  smallSize: 7,
                  backgroundColor: AppColors.danger,
                  child: Icon(item.icon, size: 22, color: color),
                ),
                _NavLabel(item.label, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RaisedAction extends StatelessWidget {
  const _RaisedAction({required this.item, required this.onTap});

  final NavItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.accent, AppColors.primary],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.surface, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(item.icon, color: AppColors.surface),
              ),
              _NavLabel(item.label, color: AppColors.body),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLabel extends StatelessWidget {
  const _NavLabel(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    // Long names shrink, but keep every icon on the same line.
    height: MediaQuery.textScalerOf(context).scale(12) * 1.25,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: AppText.smallStrong.copyWith(color: color, height: 1.2),
      ),
    ),
  );
}
