import 'package:flutter/material.dart';

import 'app.dart';
import 'core/theme/app_theme.dart';
import 'data/app_store.dart';
import 'data/hive_storage.dart';
import 'data/pin_vault.dart';
import 'widgets/basics.dart';

/// يفتح قاعدة البيانات قبل عرض التطبيق، ويعرض رسالة إن فشل فتحها.
class Bootstrap extends StatefulWidget {
  const Bootstrap({super.key});

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  late Future<AppStore> _opening = _open();

  static Future<AppStore> _open() async =>
      AppStore.open(await HiveStorage.open(), const SecurePinVault());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppStore>(
      future: _opening,
      builder: (context, snapshot) {
        final done = snapshot.connectionState == ConnectionState.done;
        final store = snapshot.data;
        if (done && store != null) return KhatiraApp(store: store);

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: !done
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const EmptyState(
                            icon: Icons.cloud_off_rounded,
                            message: 'تعذر فتح ملاحظاتكِ. أغلقي أي نافذة أخرى '
                                'للتطبيق ثم أعيدي المحاولة.',
                          ),
                          FilledButton(
                            onPressed: () =>
                                setState(() => _opening = _open()),
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
