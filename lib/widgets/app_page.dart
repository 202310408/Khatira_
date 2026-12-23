import 'package:flutter/material.dart';

import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import 'basics.dart';

/// هيكل موحد لكل الشاشات: ترويسة، ومحتوى قابل للتمرير، وتذييل اختياري.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.header,
    this.showBack = true,
    this.actions = const [],
    this.footer,
    this.gap = 16,
    this.maxWidth = Breakpoints.maxContent,
  });

  final String? title;
  final String? subtitle;

  /// بديل كامل للترويسة عند الحاجة، كما في شاشة البحث.
  final Widget? header;
  final bool showBack;
  final List<Widget> actions;
  final List<Widget> children;

  /// يبقى ثابتًا أسفل الشاشة وفوق لوحة المفاتيح.
  final Widget? footer;
  final double gap;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final padding = context.pagePadding;
    return Scaffold(
      body: SafeArea(
        bottom: footer == null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(padding, 16, padding, 24),
                child: ContentWidth(
                  maxWidth: maxWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header ??
                          PageHeader(
                            title: title ?? '',
                            subtitle: subtitle,
                            showBack: showBack,
                            actions: actions,
                          ),
                      for (final child in children) ...[
                        SizedBox(height: gap),
                        child,
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (footer != null) footer!,
          ],
        ),
      ),
    );
  }
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          if (showBack) ...[const AppBackButton(), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.headlineMedium,
                  ),
                ),
                if (subtitle != null)
                  Text(subtitle!, style: context.text.bodySmall),
              ],
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 8), action],
        ],
      ),
    );
  }
}

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    // السهم ينعكس تلقائيًا مع اتجاه اللغة.
    return RoundIconButton(
      icon: Icons.arrow_back_rounded,
      label: 'رجوع',
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
}

/// حاوية التذييل: مسافات آمنة وعرض مناسب للشاشات الكبيرة.
class PageFooter extends StatelessWidget {
  const PageFooter({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.reading,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.pagePadding,
          8,
          context.pagePadding,
          16,
        ),
        child: ContentWidth(
          maxWidth: maxWidth,
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
