import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedLockIcon extends StatelessWidget {
  const AnimatedLockIcon({
    super.key,
    required this.animation,
    required this.color,
    required this.dimension,
  });

  final Animation<double> animation;
  final Color color;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return CustomPaint(
          painter: _Painter(progress: animation.value, color: color),
          size: Size.square(dimension),
        );
      },
    );
  }
}

class _Painter extends CustomPainter {
  _Painter({required this.progress, required Color color})
    : _paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
      _keyholePaint = Paint()
        ..style = PaintingStyle.fill
        ..color = color;

  static const _phase1Threshold = 0.5;
  static const _phase2Threshold = 0.8;

  final double progress;
  final Paint _paint;
  final Paint _keyholePaint;

  @override
  void paint(Canvas canvas, Size size) {
    _paint.strokeWidth = size.width * 0.08;
    final centerX = size.width / 2;
    final dimension = math.min(size.width, size.height);
    final bodySize = Size(dimension * 0.8, dimension * 0.65);
    final shackleSize = Size(
      bodySize.width * 0.62,
      dimension - bodySize.height,
    );
    final keyholeSize = Size(bodySize.width * 0.23, bodySize.height * 0.38);

    _drawBody(canvas, centerX, bodySize, shackleSize);
    _drawShackle(canvas, centerX, shackleSize, bodySize);
    _drawKeyhole(canvas, centerX, bodySize, shackleSize, keyholeSize);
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
    final baseLineHeight = shackleSize.height * 0.4;
    final shackleRadius = shackleSize.height * 0.6;
    final bodyTop = shackleSize.height;

    final lineHeight = switch (progress) {
      <= _phase1Threshold =>
        baseLineHeight * (1 - (progress / _phase1Threshold) * 0.5),
      _ => baseLineHeight,
    };

    final phase2Progress = progress < _phase2Threshold
        ? 0.0
        : (progress - _phase2Threshold) / (1 - _phase2Threshold);

    final leftX = centerX - shackleSize.width / 2;
    final rightX = centerX + shackleSize.width / 2;

    final path = Path()
      ..moveTo(leftX, bodyTop - lineHeight * phase2Progress)
      ..lineTo(leftX, bodyTop - lineHeight)
      ..arcTo(
        Rect.fromLTWH(
          centerX - shackleSize.width / 2,
          baseLineHeight - lineHeight,
          shackleSize.width,
          shackleRadius * 2,
        ),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(rightX, bodyTop - lineHeight)
      ..lineTo(rightX, bodyTop);

    canvas.drawPath(path, _paint);
  }

  void _drawKeyhole(
    Canvas canvas,
    double centerX,
    Size bodySize,
    Size shackleSize,
    Size keyholeSize,
  ) {
    final bodyCenterY = shackleSize.height + bodySize.height / 2;
    final keyholeCenterY = bodyCenterY;

    final circleRadius = (keyholeSize.height * 0.6) / 2;

    final circleCenter = Offset(
      centerX,
      keyholeCenterY - keyholeSize.height / 2 + circleRadius,
    );
    final topWidth = keyholeSize.width * 0.4;
    final bottomWidth = keyholeSize.width * 0.5;

    final trapezoidTop = circleCenter.dy;
    final trapezoidBottom = circleCenter.dy + keyholeSize.height - circleRadius;

    final path1 = Path()
      ..addOval(Rect.fromCircle(center: circleCenter, radius: circleRadius));
    final path2 = Path()
      ..moveTo(centerX - topWidth / 2, trapezoidTop)
      ..lineTo(centerX - bottomWidth / 2, trapezoidBottom)
      ..lineTo(centerX + bottomWidth / 2, trapezoidBottom)
      ..lineTo(centerX + topWidth / 2, trapezoidTop)
      ..close();

    canvas.drawPath(
      Path.combine(PathOperation.union, path1, path2),
      _keyholePaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    if (oldDelegate is! _Painter) {
      return true;
    }
    return oldDelegate.progress != progress ||
        oldDelegate._paint.color != _paint.color ||
        oldDelegate._keyholePaint.color != _keyholePaint.color;
  }
}
