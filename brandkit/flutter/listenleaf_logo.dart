// Vector logo (no asset needed). Copy to lib/core/widgets/listenleaf_logo.dart
// Geometry mirrors brandkit/logo/listenleaf_mark_color.svg (1024 grid).
import 'dart:math' as math;
import 'package:flutter/material.dart';

class ListenLeafLogo extends StatelessWidget {
  const ListenLeafLogo({super.key, this.size = 96, this.page, this.leaf, this.arcs});
  final double size;
  final Color? page, leaf, arcs;
  @override
  Widget build(BuildContext context) => Semantics(
      label: 'ListenLeaf logo', image: true,
      child: CustomPaint(size: Size.square(size),
          painter: _P(page ?? const Color(0xFF4F46E5), leaf ?? const Color(0xFF16A34A), arcs ?? const Color(0xFF4F46E5))));
}

class _P extends CustomPainter {
  _P(this.page, this.leaf, this.arcs);
  final Color page, leaf, arcs;
  static const dx = -2.0, dy = 54.0;

  Path _left() => Path()
    ..moveTo(512, 722)..cubicTo(450, 686, 340, 672, 236, 692)..lineTo(236, 468)
    ..cubicTo(340, 448, 450, 462, 512, 504)..close();
  Path _leaf() => Path()
    ..moveTo(512, 722)..cubicTo(522, 590, 610, 462, 792, 430)..cubicTo(800, 590, 710, 700, 512, 722)..close();
  Path _vein() => Path()..moveTo(512, 722)..cubicTo(560, 620, 640, 530, 740, 478);
  Path _l1() => Path()..moveTo(286, 548)..cubicTo(340, 540, 410, 544, 460, 566);
  Path _l2() => Path()..moveTo(286, 600)..cubicTo(340, 592, 410, 596, 460, 618);

  @override
  void paint(Canvas canvas, Size s) {
    canvas.scale(s.width / 1024, s.height / 1024);
    canvas.translate(dx, dy);
    canvas.saveLayer(const Rect.fromLTWH(0, -dy, 1024, 1024), Paint());
    canvas.drawPath(_left(), Paint()..color = page..isAntiAlias = true);
    canvas.drawPath(_leaf(), Paint()..color = leaf..isAntiAlias = true);
    final cut = Paint()..blendMode = BlendMode.clear..style = PaintingStyle.stroke
      ..strokeWidth = 16..strokeCap = StrokeCap.round..isAntiAlias = true;
    for (final p in [_vein(), _l1(), _l2()]) { canvas.drawPath(p, cut); }
    canvas.restore();
    const radii = [92.0, 160.0, 228.0];
    const alphas = [1.0, 0.78, 0.55];
    for (var i = 0; i < 3; i++) {
      final paint = Paint()..color = arcs.withValues(alpha: alphas[i])..style = PaintingStyle.stroke
        ..strokeWidth = 36..strokeCap = StrokeCap.round..isAntiAlias = true;
      canvas.drawArc(Rect.fromCircle(center: const Offset(512, 440), radius: radii[i]),
          -132 * math.pi / 180, 84 * math.pi / 180, false, paint);
    }
  }
  @override
  bool shouldRepaint(_P o) => o.page != page || o.leaf != leaf || o.arcs != arcs;
}
