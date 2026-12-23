import 'package:flutter/material.dart';

import '../core/theme/app_palette.dart';

/// بطاقة ناعمة قابلة للضغط. أساس معظم عناصر التطبيق.
class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.color,
    this.radius = 22,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.onTap,
    this.onLongPress,
    this.borderColor,
  });

  final Widget child;
  final Color? color;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Material(
      color: color ?? context.palette.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: borderColor == null
            ? BorderSide.none
            : BorderSide(color: borderColor!, width: 3),
      ),
      child: onTap == null && onLongPress == null
          ? content
          : InkWell(onTap: onTap, onLongPress: onLongPress, child: content),
    );
  }
}

/// زر أيقونة دائري بمساحة لمس مريحة.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.background,
    this.foreground,
    this.size = 44,
    this.iconSize = 24,
  });

  final IconData icon;

  /// يظهر كتلميح ويقرؤه قارئ الشاشة.
  final String label;
  final VoidCallback? onPressed;
  final Color? background;
  final Color? foreground;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      iconSize: iconSize,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        backgroundColor: background ?? p.surfaceSoft,
        foregroundColor: foreground ?? p.link,
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon),
    );
  }
}

/// الزر الرئيسي بعرض المساحة المتاحة. داخل Row ضعيه في Expanded.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.background,
    this.foreground,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? background;
  final Color? foreground;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: Size.fromHeight(height),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 22), const SizedBox(width: 8)],
          Flexible(child: Text(label, textAlign: TextAlign.center)),
        ],
      ),
    );
  }
}

/// شريحة اختيار للتصفية والوسوم والتصنيفات.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.color,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? p.primary : color ?? p.surface,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: context.text.labelMedium
                      ?.copyWith(color: selected ? p.onPrimary : p.text),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// عنوان قسم مع عنصر اختياري في نهاية السطر.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: context.text.titleLarge),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// سطر إعداد مع مفتاح تشغيل.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(
            children: [
              if (icon != null) ...[Icon(icon), const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: context.text.bodyLarge),
                    if (subtitle != null)
                      Text(subtitle!, style: context.text.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
      ),
    );
  }
}

/// مربع ملون يحمل أيقونة.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.tint});

  final IconData icon;
  final NoteTint tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: context.palette.tint(tint),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, size: 22, color: context.palette.accent(tint)),
    );
  }
}

/// سطر ينقل إلى شاشة أخرى أو ينفذ إجراءً.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.icon,
    required this.tint,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.value,
  });

  final IconData icon;
  final NoteTint tint;
  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          IconBadge(icon: icon, tint: tint),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.bodyLarge),
                if (subtitle != null)
                  Text(subtitle!, style: context.text.bodySmall),
              ],
            ),
          ),
          if (value != null) Text(value!, style: context.text.bodySmall),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: context.palette.muted),
        ],
      ),
    );
  }
}

/// دوائر اختيار اللون.
class TintPicker extends StatelessWidget {
  const TintPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.includeNone = false,
  });

  final NoteTint? selected;
  final ValueChanged<NoteTint> onChanged;
  final bool includeNone;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final tint in NoteTint.values)
          if (includeNone || tint != NoteTint.none)
            Semantics(
              button: true,
              selected: tint == selected,
              label: tint.label,
              child: InkResponse(
                onTap: () => onChanged(tint),
                radius: 26,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.tint(tint),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: tint == selected ? p.link : p.border,
                      width: tint == selected ? 3 : 1,
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// تبديل بين قسمين أو أكثر.
class SegmentTabs<T> extends StatelessWidget {
  const SegmentTabs({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: p.surfaceSoft,
        shape: const StadiumBorder(),
      ),
      child: Row(
        children: [
          for (final MapEntry(key: option, value: label) in options.entries)
            Expanded(
              child: Semantics(
                button: true,
                selected: option == selected,
                child: Material(
                  color:
                      option == selected ? p.background : Colors.transparent,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onChanged(option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style:
                            context.text.labelLarge?.copyWith(color: p.title),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// شريط تقدم قائمة المهام.
class ChecklistProgress extends StatelessWidget {
  const ChecklistProgress({super.key, required this.value, this.track});

  final double value;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: ColoredBox(
          color: track ?? p.surface,
          child: AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 250),
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value.clamp(0.0, 1.0),
            heightFactor: 1,
            child: ColoredBox(color: p.accent(NoteTint.sage)),
          ),
        ),
      ),
    );
  }
}

/// رسالة لطيفة عندما لا يوجد محتوى.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          Icon(icon, size: 48, color: context.palette.muted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge
                ?.copyWith(color: context.palette.muted),
          ),
        ],
      ),
    );
  }
}
