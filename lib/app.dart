import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/app_store.dart';
import 'screens/lock_screen.dart';
import 'screens/shell_screen.dart';
import 'screens/welcome_screen.dart';

/// جذر التطبيق: الثيم واللغة ورسائل الأخطاء والقفل عند المغادرة.
class KhatiraApp extends StatefulWidget {
  const KhatiraApp({super.key, required this.store});

  final AppStore store;

  @override
  State<KhatiraApp> createState() => _KhatiraAppState();
}

class _KhatiraAppState extends State<KhatiraApp> with WidgetsBindingObserver {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  late bool _lockVisible = widget.store.onboarded && widget.store.lockEnabled;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.error.addListener(_showError);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showError());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.store.error.removeListener(_showError);
    super.dispose();
  }

  /// أي خطأ في التخزين يصل إلى هنا ويظهر أسفل الشاشة.
  void _showError() {
    final message = widget.store.error.value;
    if (message == null) return;
    widget.store.error.value = null;
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final store = widget.store;
    if (state != AppLifecycleState.hidden) return;
    store.flush();
    if (!store.onboarded || !store.lockEnabled || _lockVisible) return;

    _lockVisible = true;
    _navigatorKey.currentState
        ?.push(
          MaterialPageRoute<void>(
            builder: (context) => LockScreen.unlock(
              onDone: () => Navigator.of(context).pop(),
            ),
          ),
        )
        .then((_) => _lockVisible = false);
  }

  Widget _firstScreen() {
    if (!widget.store.onboarded) return const WelcomeScreen();
    if (!widget.store.lockEnabled) return const ShellScreen();
    return LockScreen.unlock(
      onDone: () {
        _lockVisible = false;
        _navigatorKey.currentState?.pushReplacement(
          MaterialPageRoute<void>(builder: (_) => const ShellScreen()),
        );
      },
    );
  }

  late final Widget _home = _firstScreen();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppStore>.value(
      value: widget.store,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: widget.store.themeMode,
        builder: (context, mode, _) => MaterialApp(
          title: 'خاطرة',
          debugShowCheckedModeBanner: false,
          navigatorKey: _navigatorKey,
          scaffoldMessengerKey: _messengerKey,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          // اللغة العربية تجعل كل الواجهات من اليمين إلى اليسار تلقائيًا.
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: _home,
        ),
      ),
    );
  }
}
