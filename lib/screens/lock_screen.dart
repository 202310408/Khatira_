import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_palette.dart';
import '../core/validators.dart';
import '../data/app_scope.dart';
import '../widgets/basics.dart';
import '../widgets/scene_art.dart';

/// شاشة الرمز السري، لإنشائه أو لفتح التطبيق به.
class LockScreen extends StatefulWidget {
  const LockScreen.create({super.key, required this.onDone})
      : isUnlock = false;
  const LockScreen.unlock({super.key, required this.onDone}) : isUnlock = true;

  final bool isUnlock;
  final VoidCallback onDone;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  static const _length = 4;
  static const _maxFailures = 5;

  String _entered = '';
  String? _first;
  String? _error;
  bool _busy = false;
  int _failures = 0;
  DateTime? _blockedUntil;

  String get _prompt {
    if (_error != null) return _error!;
    if (widget.isUnlock) return 'أدخلي الرمز السري';
    return _first == null ? 'اختاري رمزًا من 4 أرقام' : 'أعيدي كتابة الرمز';
  }

  void _add(int digit) {
    if (_busy || _entered.length >= _length) return;
    final wait = _blockedUntil?.difference(DateTime.now()).inSeconds ?? 0;
    if (wait > 0) {
      setState(() => _error = 'محاولات كثيرة، انتظري $wait ثانية');
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _error = null;
      _entered += '$digit';
    });
    if (_entered.length == _length) _submit();
  }

  void _erase() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _submit() async {
    final store = context.readStore;
    if (widget.isUnlock) {
      _busy = true;
      final correct = await store.checkPin(_entered);
      _busy = false;
      if (!mounted) return;
      if (correct) {
        widget.onDone();
        return;
      }
      _failures++;
      if (_failures % _maxFailures == 0) {
        _blockedUntil = DateTime.now().add(const Duration(seconds: 30));
        _reset('محاولات كثيرة، انتظري 30 ثانية');
      } else {
        _reset('الرمز غير صحيح، حاولي مرة أخرى');
      }
    } else if (_first == null) {
      final weak = Validators.pin(_entered);
      if (weak != null) {
        _reset(weak);
        return;
      }
      setState(() {
        _first = _entered;
        _entered = '';
      });
    } else if (_first == _entered) {
      _busy = true;
      final saved = await store.setPin(_entered);
      _busy = false;
      if (!mounted) return;
      if (saved) {
        widget.onDone();
      } else {
        _first = null;
        _reset('تعذر حفظ الرمز، حاولي مرة أخرى');
      }
    } else {
      _first = null;
      _reset('الرمزان غير متطابقين، ابدئي من جديد');
    }
  }

  void _reset(String error) {
    HapticFeedback.heavyImpact();
    setState(() {
      _entered = '';
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final store = context.store;
    final name = store.userName;

    Widget digit(int n) => _KeypadButton(
          onTap: () => _add(n),
          child: Text(
            '$n',
            style: context.text.headlineMedium?.copyWith(color: p.text),
          ),
        );

    return PopScope(
      canPop: !widget.isUnlock,
      child: Scaffold(
        backgroundColor: p.surfaceSoft,
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      SceneAvatar(store.avatar, size: 96, border: 4),
                      const SizedBox(height: 16),
                      Text(
                        !widget.isUnlock
                            ? 'رمز القفل'
                            : name.isEmpty
                                ? 'أهلًا بعودتكِ'
                                : 'أهلًا $name',
                        style: context.text.headlineMedium,
                      ),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _prompt,
                          textAlign: TextAlign.center,
                          style: context.text.bodyLarge?.copyWith(
                            color: _error == null
                                ? p.muted
                                : p.accent(NoteTint.rose),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // الأرقام والنقاط تُقرأ من اليسار إلى اليمين.
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Column(
                          children: [
                            Semantics(
                              label: 'أُدخل ${_entered.length} من $_length',
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var i = 0; i < _length; i++)
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 150),
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 9),
                                      width: 16,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: i < _entered.length
                                            ? p.link
                                            : p.border,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            for (final row in const [
                              [1, 2, 3],
                              [4, 5, 6],
                              [7, 8, 9],
                            ])
                              _KeypadRow([for (final n in row) digit(n)]),
                            _KeypadRow([
                              const SizedBox.square(dimension: 72),
                              digit(0),
                              _KeypadButton(
                                color: Colors.transparent,
                                label: 'مسح',
                                onTap: _erase,
                                child: const Icon(
                                  Icons.backspace_outlined,
                                  size: 26,
                                ),
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!widget.isUnlock)
                PositionedDirectional(
                  top: 12,
                  start: 16,
                  child: RoundIconButton(
                    icon: Icons.close_rounded,
                    label: 'إلغاء',
                    background: p.surface,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeypadRow extends StatelessWidget {
  const _KeypadRow(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final child in children)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: child,
            ),
        ],
      ),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  const _KeypadButton({
    required this.child,
    required this.onTap,
    this.color,
    this.label,
  });

  final Widget child;
  final VoidCallback onTap;
  final Color? color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: color ?? context.palette.surface,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(dimension: 72, child: Center(child: child)),
        ),
      ),
    );
  }
}
