import 'package:flutter/material.dart';

import '../core/arabic_format.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../core/validators.dart';
import '../data/app_scope.dart';
import '../data/app_store.dart';
import '../widgets/app_page.dart';
import '../widgets/avatar_picker.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import 'backup_screen.dart';
import 'lock_screen.dart';
import 'storage_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editName(BuildContext context, AppStore store) async {
    final values = await promptFor(
      context,
      title: 'اسمكِ',
      fields: [PromptField(
          'الاسم',
          initial: store.userName,
          validator: Validators.userName,
        )],
    );
    if (values != null) store.update(() => store.userName = values.first);
  }

  void _setLock(BuildContext context, AppStore store, bool enabled) {
    if (enabled) {
      final navigator = Navigator.of(context);
      context.push<void>(LockScreen.create(onDone: navigator.pop));
    } else {
      store.setPin(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final p = context.palette;

    return AppPage(
      title: 'الإعدادات',
      showBack: false,
      maxWidth: Breakpoints.reading,
      gap: 14,
      children: [
        SoftCard(
          color: p.hero,
          radius: 26,
          child: Row(
            children: [
              AvatarButton(
                scene: store.avatar,
                onChanged: (scene) => store.update(() => store.avatar = scene),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.userName.isEmpty ? 'بدون اسم' : store.userName,
                      style: context.text.titleLarge?.copyWith(fontSize: 21),
                    ),
                    Text(
                      'ملف محلي على هذا الجهاز',
                      style:
                          context.text.bodyMedium?.copyWith(color: p.softText),
                    ),
                  ],
                ),
              ),
              RoundIconButton(
                icon: Icons.edit_outlined,
                label: 'تعديل الاسم',
                background: p.background,
                onPressed: () => _editName(context, store),
              ),
            ],
          ),
        ),
        const SectionTitle('المظهر'),
        AdaptiveGrid(
          minTileWidth: 90,
          maxColumns: 3,
          children: [
            for (final (mode, label, icon) in const [
              (ThemeMode.light, 'فاتح', Icons.light_mode_outlined),
              (ThemeMode.dark, 'داكن', Icons.dark_mode_outlined),
              (ThemeMode.system, 'تلقائي', Icons.brightness_auto_outlined),
            ])
              SoftCard(
                borderColor:
                    store.themeMode.value == mode ? p.link : Colors.transparent,
                onTap: () => store.setThemeMode(mode),
                child: Column(
                  children: [
                    Icon(icon),
                    const SizedBox(height: 6),
                    Text(label, style: context.text.labelLarge),
                  ],
                ),
              ),
          ],
        ),
        Text('لون الملاحظات الجديدة', style: context.text.labelMedium),
        TintPicker(
          includeNone: true,
          selected: store.defaultTint,
          onChanged: (tint) => store.update(() => store.defaultTint = tint),
        ),
        const SectionTitle('الخصوصية'),
        SoftCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              SwitchRow(
                icon: Icons.lock_outline_rounded,
                title: 'القفل برمز سري',
                value: store.lockEnabled,
                onChanged: (value) => _setLock(context, store, value),
              ),
            ],
          ),
        ),
        LinkRow(
          icon: Icons.save_alt_rounded,
          tint: NoteTint.sage,
          title: 'النسخ والتصدير',
          onTap: () => context.push<void>(const BackupScreen()),
        ),
        LinkRow(
          icon: Icons.pie_chart_outline_rounded,
          tint: NoteTint.butter,
          title: 'مساحة التخزين',
          value: ArabicFormat.size(store.totalMb),
          onTap: () => context.push<void>(const StorageScreen()),
        ),
      ],
    );
  }
}
