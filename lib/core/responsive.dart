import 'package:flutter/material.dart';

/// نقاط التحول بين أحجام الشاشات.
abstract final class Breakpoints {
  static const double tablet = 600;
  static const double maxContent = 1080;

  /// عرض مريح للنماذج وصفحات القراءة على الشاشات الكبيرة.
  static const double reading = 680;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isPhone => screenWidth < Breakpoints.tablet;
  double get pagePadding => isPhone ? 20 : 32;
}

/// يوسّط المحتوى ويمنع تمدده على الشاشات العريضة.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.maxContent,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

int _columnsFor(double width, double minTile, double gap, int maxColumns) =>
    ((width + gap) / (minTile + gap)).floor().clamp(1, maxColumns);

/// شبكة يتغير عدد أعمدتها حسب العرض المتاح، وارتفاع عناصر كل صف متساوٍ.
class AdaptiveGrid extends StatelessWidget {
  const AdaptiveGrid({
    super.key,
    required this.children,
    required this.minTileWidth,
    this.maxColumns = 4,
    this.gap = 10,
  });

  final List<Widget> children;
  final double minTileWidth;
  final int maxColumns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns =
            _columnsFor(constraints.maxWidth, minTileWidth, gap, maxColumns);
        return Column(
          children: [
            for (var start = 0; start < children.length; start += columns)
              Padding(
                padding: EdgeInsets.only(top: start == 0 ? 0 : gap),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < columns; i++) ...[
                        if (i > 0) SizedBox(width: gap),
                        Expanded(
                          child: start + i < children.length
                              ? children[start + i]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// أعمدة بارتفاعات متفاوتة لمعرض الصور.
class MasonryColumns extends StatelessWidget {
  const MasonryColumns({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.minTileWidth = 150,
    this.gap = 10,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double minTileWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsFor(constraints.maxWidth, minTileWidth, gap, 5);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) SizedBox(width: gap),
              Expanded(
                child: Column(
                  children: [
                    for (var i = c; i < itemCount; i += columns)
                      Padding(
                        padding: EdgeInsets.only(bottom: gap),
                        child: AspectRatio(
                          aspectRatio:
                              (c + i ~/ columns).isEven ? 0.82 : 1.36,
                          child: itemBuilder(context, i),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
