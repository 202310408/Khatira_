import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/arabic_format.dart';
import '../core/responsive.dart';
import '../core/theme/app_palette.dart';
import '../data/app_scope.dart';
import '../widgets/app_page.dart';
import '../widgets/basics.dart';
import '../widgets/dialogs.dart';

typedef _Part = ({String label, IconData icon, double mb, Color color});

class StorageScreen extends StatelessWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.store;
    final p = context.palette;
    final unused = store.unusedImageIds.length;
    final parts = <_Part>[
      (
        label: 'الصور',
        icon: Icons.image_outlined,
        mb: store.imagesMb,
        color: const Color(0xFFD98FA8),
      ),
      (
        label: 'الملاحظات',
        icon: Icons.notes_rounded,
        mb: store.notesMb,
        color: const Color(0xFF7C9C83),
      ),
    ];

    final chart = Center(
      child: SizedBox.square(
        dimension: 210,
        child: CustomPaint(
          painter: _DonutPainter(parts: parts, track: p.surfaceSoft),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  ArabicFormat.size(store.totalMb),
                  style: context.text.titleLarge
                      ?.copyWith(fontSize: 22, color: p.title),
                ),
                Text('المستخدم', style: context.text.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
    final legend = Column(
      children: [for (final part in parts) _LegendRow(part: part)],
    );

    return AppPage(
      title: 'مساحة التخزين',
      maxWidth: Breakpoints.reading,
      children: [
        SoftCard(
          radius: 28,
          padding: const EdgeInsets.all(18),
          child: context.isPhone
              ? Column(
                  children: [chart, const SizedBox(height: 10), legend],
                )
              : Row(
                  children: [
                    chart,
                    const SizedBox(width: 24),
                    Expanded(child: legend),
                  ],
                ),
        ),
        SoftCard(
          color: p.tint(NoteTint.butter),
          radius: 24,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('صور غير مستخدمة', style: context.text.labelLarge),
                    Text(
                      unused == 0
                          ? 'لا شيء للتنظيف الآن'
                          : 'عددها $unused، ولم تعد في أي ملاحظة',
                      style:
                          context.text.bodyMedium?.copyWith(color: p.softText),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: unused == 0
                    ? null
                    : () async {
                        final cleaned = await store.cleanUnusedImages();
                        if (cleaned && context.mounted) {
                          context.showMessage('أصبحت مساحتكِ أخف');
                        }
                      },
                child: const Text('تنظيف'),
              ),
            ],
          ),
        ),
        SoftCard(
          color: p.surfaceSoft,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              SwitchRow(
                title: 'تنظيف تلقائي',
                subtitle: 'حذف الصور غير المستخدمة عند فتح التطبيق',
                value: store.autoClean,
                onChanged: (value) =>
                    store.update(() => store.autoClean = value),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.part});

  final _Part part;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: part.color,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          const SizedBox(width: 12),
          Icon(part.icon, size: 22, color: context.palette.muted),
          const SizedBox(width: 12),
          Expanded(child: Text(part.label, style: context.text.bodyLarge)),
          Text(ArabicFormat.size(part.mb), style: context.text.labelLarge),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.parts, required this.track});

  final List<_Part> parts;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 26.0;
    final rect = (Offset.zero & size).deflate(stroke / 2 + 6);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);

    final total = parts.fold<double>(0, (sum, part) => sum + part.mb);
    if (total == 0) return;
    const gap = 0.04;
    var start = -math.pi / 2;
    for (final part in parts) {
      final sweep = part.mb / total * math.pi * 2;
      if (sweep > gap) {
        canvas.drawArc(
          rect,
          start,
          sweep - gap,
          false,
          paint..color = part.color,
        );
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter oldDelegate) =>
      oldDelegate.track != track || oldDelegate.parts != parts;
}
