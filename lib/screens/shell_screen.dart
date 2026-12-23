import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../widgets/app_navigation.dart';
import '../widgets/note_actions.dart';
import 'folders_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'templates_screen.dart';

/// الهيكل الرئيسي: يبدّل بين شريط سفلي وشريط جانبي حسب عرض الشاشة.
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  // يحافظ على حالة الصفحات عند تدوير الجهاز وتغير مكان الشريط.
  final _pagesKey = GlobalKey();
  AppTab _tab = AppTab.home;

  void _select(AppTab tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final pages = IndexedStack(
      key: _pagesKey,
      index: _tab.index,
      children: [
        HomeScreen(onOpenTab: _select),
        const FoldersScreen(),
        const TemplatesScreen(),
        const SettingsScreen(),
      ],
    );
    final navigation = AppNavigation(
      axis: context.isPhone ? Axis.horizontal : Axis.vertical,
      current: _tab,
      onSelect: _select,
      onCreate: () => openNote(context),
    );

    return PopScope(
      // زر الرجوع يعيد إلى الرئيسية أولًا.
      canPop: _tab == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(AppTab.home);
      },
      child: context.isPhone
          ? Scaffold(body: pages, bottomNavigationBar: navigation)
          : Scaffold(
              body: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [navigation, Expanded(child: pages)],
              ),
            ),
    );
  }
}
