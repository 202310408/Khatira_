import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../core/validators.dart';
import '../data/app_scope.dart';
import '../data/models.dart';
import '../widgets/avatar_picker.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';
import '../widgets/scene_art.dart';
import 'lock_screen.dart';
import 'shell_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _name = TextEditingController();
  Scene _avatar = Scene.flower;
  bool _useLock = false;
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _start() {
    setState(() => _nameError = Validators.userName(_name.text));
    if (_nameError != null) return;
    if (_useLock) {
      context.push<void>(LockScreen.create(onDone: _finish));
    } else {
      _finish();
    }
  }

  void _finish() {
    final store = context.readStore;
    store.update(() {
      store
        ..userName = _name.text.trim()
        ..avatar = _avatar
        ..onboarded = true;
    });
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const ShellScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    const art = CustomPaint(
      painter: LavenderFieldPainter(),
      child: SizedBox.expand(),
    );
    final form = _buildForm(context);

    return Scaffold(
      body: context.isPhone
          ? SingleChildScrollView(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.elliptical(size.width / 2, 64),
                    ),
                    child: SizedBox(
                      height: (size.height * 0.42).clamp(220.0, 372.0),
                      width: double.infinity,
                      child: art,
                    ),
                  ),
                  SafeArea(top: false, child: form),
                ],
              ),
            )
          : Row(
              children: [
                const Expanded(child: art),
                Expanded(
                  child: SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: form,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'خاطرة',
            textAlign: TextAlign.center,
            style: context.text.displaySmall,
          ),
          Text(
            'ملاحظاتكِ في مكان هادئ، على جهازكِ وحدكِ',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(color: p.muted),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              AvatarButton(
                scene: _avatar,
                size: 64,
                onChanged: (scene) => setState(() => _avatar = scene),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: TextField(
                  controller: _name,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'ما اسمكِ؟',
                    errorText: _nameError,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SoftCard(
            color: p.surfaceSoft,
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SwitchRow(
              icon: Icons.lock_outline_rounded,
              title: 'قفل التطبيق برمز سري',
              value: _useLock,
              onChanged: (value) => setState(() => _useLock = value),
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(label: 'ابدئي الكتابة', height: 56, onPressed: _start),
          const SizedBox(height: 12),
          Text(
            'بدون حساب، وبدون إنترنت',
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}
