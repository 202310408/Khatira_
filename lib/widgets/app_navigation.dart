import 'package:flutter/material.dart';

import '../core/theme/app_palette.dart';

enum AppTab {
  home('الرئيسية', Icons.home_outlined, Icons.home_rounded),
  folders('المجلدات', Icons.folder_outlined, Icons.folder_rounded),
  templates('القوالب', Icons.grid_view_outlined, Icons.grid_view_rounded),
  settings('الإعدادات', Icons.tune_outlined, Icons.tune_rounded);

  const AppTab(this.label, this.icon, this.activeIcon);
  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// شريط سفلي على الجوال، وجانبي على الأجهزة الأعرض.
class AppNavigation extends StatelessWidget {
  const AppNavigation({
    super.key,
    required this.axis,
    required this.current,
    required this.onSelect,
    required this.onCreate,
  });

  final Axis axis;
  final AppTab current;
  final ValueChanged<AppTab> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final horizontal = axis == Axis.horizontal;

    Widget item(AppTab tab) => _NavItem(
          tab: tab,
          selected: tab == current,
          onTap: () => onSelect(tab),
        );
    final create = SizedBox.square(
      dimension: 60,
      child: IconButton.filled(
        tooltip: 'ملاحظة جديدة',
        onPressed: onCreate,
        iconSize: 30,
        style: IconButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
        ),
        icon: const Icon(Icons.add_rounded),
      ),
    );

    if (horizontal) {
      return Material(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Row(
              children: [
                Expanded(child: item(AppTab.home)),
                Expanded(child: item(AppTab.folders)),
                create,
                Expanded(child: item(AppTab.templates)),
                Expanded(child: item(AppTab.settings)),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      color: p.surface,
      child: SafeArea(
        child: SizedBox(
          width: 104,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
            child: Column(
              children: [
                create,
                const SizedBox(height: 20),
                for (final tab in AppTab.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(width: double.infinity, child: item(tab)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.palette.link : context.palette.muted;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? tab.activeIcon : tab.icon, color: color),
              const SizedBox(height: 2),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
