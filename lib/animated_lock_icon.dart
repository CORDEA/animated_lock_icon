import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedLockIcon extends StatelessWidget {
  const AnimatedLockIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _Painter(), size: const Size(48, 48));
  }
}

class _Painter extends CustomPainter {
  final _paint = Paint()
    ..color = Colors.black
    ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    _paint.strokeWidth = size.width * 0.06;
    final centerX = size.width / 2;
    final dimension = math.min(size.width, size.height);
    final bodySize = Size(dimension * 0.8, dimension * 0.65);
    final shackleSize = Size(
      bodySize.width * 0.62,
      dimension - bodySize.height,
    );

    _drawBody(canvas, centerX, bodySize, shackleSize);
    _drawShackle(canvas, centerX, shackleSize, bodySize);
  }

  void _drawBody(
    Canvas canvas,
    double centerX,
    Size bodySize,
    Size shackleSize,
  ) {
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX, shackleSize.height + bodySize.height / 2),
        width: bodySize.width,
        height: bodySize.height,
      ),
      Radius.circular(bodySize.width * 0.13),
    );
    canvas.drawRRect(bodyRect, _paint);
  }

  void _drawShackle(
    Canvas canvas,
    double centerX,
    Size shackleSize,
    Size bodySize,
  ) {
    final lineHeight = shackleSize.height * 0.4;
    final shackleRadius = shackleSize.height * 0.6;

    final path = Path()
      ..moveTo(centerX - shackleSize.width / 2, shackleSize.height)
      ..lineTo(centerX - shackleSize.width / 2, shackleSize.height - lineHeight)
      ..arcTo(
        Rect.fromLTWH(
          centerX - shackleSize.width / 2,
          0,
          shackleSize.width,
          shackleRadius * 2,
        ),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(centerX + shackleSize.width / 2, shackleSize.height - lineHeight)
      ..lineTo(centerX + shackleSize.width / 2, shackleSize.height);

    canvas.drawPath(path, _paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}
