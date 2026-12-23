import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';

/// رسم يملأ المساحة المتاحة له. يجب أن يكون داخل حجم محدد.
class SceneArt extends StatelessWidget {
  const SceneArt(this.scene, {super.key});

  final Scene scene;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: CustomPaint(
        painter: _ScenePainter(scene),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class SceneAvatar extends StatelessWidget {
  const SceneAvatar(this.scene, {super.key, this.size = 52, this.border = 0});

  final Scene scene;
  final double size;
  final double border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(border),
      decoration:
          const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: ClipOval(child: SceneArt(scene)),
    );
  }
}

const _purple = Color(0xFF7A4E8C);
const _purpleSoft = Color(0xFFA67DBA);
const _lilac = Color(0xFFC9B4DE);
const _rose = Color(0xFFD98FA8);
const _roseSoft = Color(0xFFEDBBCB);
const _stem = Color(0xFF5F7F68);
const _leaf = Color(0xFF7C9C83);
const _hill = Color(0xFF9DBBA2);
const _sun = Color(0xFFFBEFD0);

Paint _fill(Color color) => Paint()..color = color;

Paint _stroke(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

/// يكبّر لوحة الرسم الأصلية لتغطي الحجم المتاح كاملًا.
void _cover(Canvas canvas, Size size, Size art) {
  final scale = math.max(size.width / art.width, size.height / art.height);
  canvas
    ..translate(
      (size.width - art.width * scale) / 2,
      (size.height - art.height * scale) / 2,
    )
    ..scale(scale);
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.scene);

  final Scene scene;
  static const _art = Size(200, 150);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    _cover(canvas, size, _art);
    switch (scene) {
      case Scene.hills:
        _hills(canvas);
      case Scene.sea:
        _sea(canvas);
      case Scene.coffee:
        _coffee(canvas);
      case Scene.flower:
        _flower(canvas);
      case Scene.books:
        _books(canvas);
    }
    canvas.restore();
  }

  void _background(Canvas canvas, Color color, [double top = 0]) =>
      canvas.drawRect(Rect.fromLTRB(-1, top, 201, 151), _fill(color));

  void _polygon(Canvas canvas, List<Offset> points, Color color) =>
      canvas.drawPath(Path()..addPolygon(points, true), _fill(color));

  void _hills(Canvas canvas) {
    _background(canvas, const Color(0xFFD5E3EE));
    canvas.drawCircle(const Offset(46, 40), 15, _fill(_sun));
    _polygon(
      canvas,
      const [Offset(20, 120), Offset(84, 40), Offset(140, 120)],
      _purpleSoft,
    );
    _polygon(
      canvas,
      const [Offset(84, 40), Offset(70, 58), Offset(84, 64), Offset(97, 58)],
      Colors.white,
    );
    _polygon(
      canvas,
      const [Offset(90, 120), Offset(144, 58), Offset(200, 120)],
      _lilac,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-1, 112)
        ..cubicTo(60, 92, 130, 124, 201, 102)
        ..lineTo(201, 151)
        ..lineTo(-1, 151)
        ..close(),
      _fill(_hill),
    );
  }

  void _sea(Canvas canvas) {
    _background(canvas, const Color(0xFFF6D9DF));
    canvas.drawCircle(const Offset(140, 66), 22, _fill(_sun));
    _background(canvas, const Color(0xFFA9C6DC), 78);
    canvas.drawPath(
      Path()
        ..moveTo(-1, 104)
        ..quadraticBezierTo(25, 95, 50, 104)
        ..quadraticBezierTo(75, 113, 100, 104)
        ..quadraticBezierTo(125, 95, 150, 104)
        ..quadraticBezierTo(175, 113, 201, 104)
        ..lineTo(201, 151)
        ..lineTo(-1, 151)
        ..close(),
      _fill(const Color(0xFF86ABC8)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-1, 130)
        ..quadraticBezierTo(40, 116, 100, 128)
        ..quadraticBezierTo(160, 140, 201, 124)
        ..lineTo(201, 151)
        ..lineTo(-1, 151)
        ..close(),
      _fill(const Color(0xFFF3E2BE)),
    );
    _polygon(
      canvas,
      const [Offset(52, 92), Offset(72, 92), Offset(67, 100), Offset(56, 100)],
      _purple,
    );
    _polygon(
      canvas,
      const [Offset(61, 90), Offset(61, 62), Offset(76, 86)],
      Colors.white,
    );
  }

  void _coffee(Canvas canvas) {
    _background(canvas, const Color(0xFFF3E2BE));
    _background(canvas, const Color(0xFFE2B9A4), 106);
    canvas.drawArc(
      const Rect.fromLTWH(122, 70, 24, 24),
      -math.pi / 2,
      math.pi,
      false,
      _stroke(Colors.white, 7),
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTRB(66, 62, 128, 116),
        bottomLeft: const Radius.circular(24),
        bottomRight: const Radius.circular(24),
      ),
      _fill(Colors.white),
    );
    for (final x in [86.0, 106.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 50)
          ..quadraticBezierTo(x - 6, 41, x, 33),
        _stroke(const Color(0xFFB98570), 4),
      );
    }
  }

  void _flower(Canvas canvas) {
    _background(canvas, const Color(0xFFCFE0CF));
    canvas.drawPath(
      Path()
        ..moveTo(100, 151)
        ..cubicTo(98, 120, 102, 100, 100, 78)
        ..moveTo(100, 126)
        ..cubicTo(80, 122, 72, 110, 70, 100)
        ..moveTo(100, 116)
        ..cubicTo(120, 112, 128, 100, 130, 90),
      _stroke(_stem, 5),
    );
    for (final petal in const [
      Offset(100, 40),
      Offset(121, 55),
      Offset(113, 79),
      Offset(87, 79),
      Offset(79, 55),
    ]) {
      canvas.drawCircle(petal, 17, _fill(_rose));
    }
    canvas.drawCircle(const Offset(100, 61), 12, _fill(_sun));
  }

  void _books(Canvas canvas) {
    _background(canvas, const Color(0xFFE4D8F0));
    _background(canvas, _lilac, 112);
    void book(double x, double y, double width, Color color) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, width, 20),
            const Radius.circular(4),
          ),
          _fill(color),
        );
    book(48, 92, 104, _rose);
    book(58, 72, 88, _leaf);
    book(52, 52, 96, _purple);
    canvas.drawPath(
      Path()
        ..moveTo(96, 52)
        ..quadraticBezierTo(100, 32, 118, 28)
        ..quadraticBezierTo(118, 46, 96, 52)
        ..close(),
      _fill(_hill),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => oldDelegate.scene != scene;
}

/// حقل اللافندر في شاشة الترحيب.
class LavenderFieldPainter extends CustomPainter {
  const LavenderFieldPainter();

  static const _art = Size(390, 372);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, _fill(const Color(0xFFDCCDEB)));

    // على الشاشات العريضة تمتد التلال بينما تبقى الأزهار في الوسط.
    final scale = size.height / _art.height;
    final side = math.max(0.0, (size.width / scale - _art.width) / 2) + 1;
    canvas
      ..translate((size.width - _art.width * scale) / 2, 0)
      ..scale(scale);

    canvas.drawCircle(const Offset(112, 112), 50, _fill(_sun));
    _hillPath(canvas, side, _lilac, 262, 236, [
      [70, 214, 140, 232, 205, 256],
      [270, 280, 330, 286, 390, 236],
    ]);
    _hillPath(canvas, side, const Color(0xFFB7CDB8), 312, 288, [
      [90, 268, 170, 306, 250, 298],
      [330, 290, 350, 268, 390, 288],
    ]);
    _bird(canvas, const Offset(262, 92), 10);
    _bird(canvas, const Offset(314, 126), 7);

    _leafShape(canvas, const Offset(197, 318), -1);
    _leafShape(canvas, const Offset(196, 300), 1);
    _sprig(canvas, const Offset(199, 178), 1, 176, _purple, _purpleSoft);
    _sprig(canvas, const Offset(70, 232), 0.76, 176, _rose, _roseSoft);
    _sprig(canvas, const Offset(311, 226), 0.8, 176, _rose, _roseSoft);
    canvas.restore();
  }

  void _hillPath(Canvas canvas, double side, Color color, double startY,
      double endY, List<List<double>> curves) {
    final path = Path()
      ..moveTo(-side, _art.height + 1)
      ..lineTo(-side, startY)
      ..lineTo(0, startY);
    for (final c in curves) {
      path.cubicTo(c[0], c[1], c[2], c[3], c[4], c[5]);
    }
    path
      ..lineTo(_art.width + side, endY)
      ..lineTo(_art.width + side, _art.height + 1)
      ..close();
    canvas.drawPath(path, _fill(color));
  }

  void _bird(Canvas canvas, Offset start, double wing) {
    canvas.drawPath(
      Path()
        ..moveTo(start.dx, start.dy)
        ..relativeQuadraticBezierTo(wing, -wing * 1.3, wing * 2, 0)
        ..relativeQuadraticBezierTo(wing, -wing * 1.3, wing * 2, 0),
      _stroke(_purple, 3),
    );
  }

  void _leafShape(Canvas canvas, Offset base, double direction) {
    canvas.drawPath(
      Path()
        ..moveTo(base.dx, base.dy)
        ..relativeCubicTo(
            22 * direction, -7, 33 * direction, -22, 36 * direction, -41)
        ..relativeCubicTo(
            -21 * direction, 5, -34 * direction, 19, -36 * direction, 41)
        ..close(),
      _fill(_leaf),
    );
  }

  void _sprig(Canvas canvas, Offset center, double scale, double stemLength,
      Color dark, Color light) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(scale);
    canvas.drawPath(
      Path()
        ..moveTo(0, -20)
        ..cubicTo(-6, 50, 2, 110, -3, stemLength),
      _stroke(_stem, 4),
    );
    void petal(double x, double y, double degrees, Color color) {
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(degrees * math.pi / 180)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: 18, height: 27),
          _fill(color),
        )
        ..restore();
    }

    petal(0, -40, 0, dark);
    for (final (y, color) in [(-18.0, dark), (5.0, light), (27.0, dark)]) {
      petal(-14, y, -28, color);
      petal(14, y + 1, 28, color);
    }
    petal(0, -6, 0, light);
    petal(-1, 40, 0, light);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LavenderFieldPainter oldDelegate) => false;
}
