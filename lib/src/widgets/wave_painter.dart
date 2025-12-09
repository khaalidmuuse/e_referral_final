// lib/src/widgets/wave_painter.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  final Color color;
  final double waveHeight;
  final double waveFrequency;
  final double wavePhase;

  WavePainter({
    required this.color,
    this.waveHeight = 20.0,
    this.waveFrequency = 1.0,
    this.wavePhase = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height);

    for (double x = 0; x <= size.width; x++) {
      final y =
          size.height -
          (waveHeight *
              (1 +
                  (math.sin(
                        (x / size.width * 2 * math.pi * waveFrequency) +
                            wavePhase,
                      ) /
                      2)));
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(WavePainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.waveHeight != waveHeight ||
        oldDelegate.waveFrequency != waveFrequency ||
        oldDelegate.wavePhase != wavePhase;
  }
}
