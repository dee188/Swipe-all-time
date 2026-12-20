// Simple waveform painter
import 'package:flutter/material.dart';

class WavePainter extends CustomPainter {
  final List<int> wave;
  WavePainter(this.wave);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = Colors.black.withValues(alpha: .6);
    final n = wave.isEmpty ? 1 : wave.length;
    final step = size.width / n;
    for (var i = 0; i < n; i++) {
      final v = wave.isEmpty ? 10 : wave[i].clamp(0, 100).toDouble();
      final h = (v / 100.0) * size.height;
      final x = i * step + step / 2;
      canvas.drawLine(
          Offset(x, size.height - h), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant WavePainter old) => old.wave != wave;
}
