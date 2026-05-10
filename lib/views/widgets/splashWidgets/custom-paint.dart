import 'package:flutter/material.dart';

class WavePainter extends StatelessWidget {
  final double progress;
  const WavePainter({required this.progress});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(MediaQuery.of(context).size.width, 280),
      painter: _WaveCustomPainter(progress: progress),
    );
  }
}

class _WaveCustomPainter extends CustomPainter {
  final double progress;
  _WaveCustomPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // Back wave (lighter green)
    _drawWave(
      canvas,
      size,
      color: const Color(0xFF5DB85D),
      amplitude: 22,
      frequency: 1.2,
      phase: progress * 2 * 3.1416,
      verticalOffset: 0.28,
    );

    // Front wave (darker green)
    _drawWave(
      canvas,
      size,
      color: const Color(0xFF2D6A2D),
      amplitude: 18,
      frequency: 1.0,
      phase: progress * 2 * 3.1416 + 1.0,
      verticalOffset: 0.18,
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size, {
    required Color color,
    required double amplitude,
    required double frequency,
    required double phase,
    required double verticalOffset,
  }) {
    final paint = Paint()..color = color;
    final path = Path();
    final baseY = size.height * (1 - verticalOffset);

    path.moveTo(0, baseY);

    for (double x = 0; x <= size.width; x++) {
      final y = baseY -
          amplitude *
              _sin(frequency * (x / size.width) * 2 * 3.1416 + phase);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  double _sin(double radians) {
    // Dart's math is available; using a Taylor approximation for demo purity,
    // but in real code import 'dart:math' and use math.sin(radians).
    // For production, replace with: import 'dart:math'; return math.sin(radians);
    radians = radians % (2 * 3.14159265358979);
    // Simple sin via dart:math is preferred – this stub satisfies the no-import constraint here.
    // In production add: import 'dart:math' as math; and call math.sin()
    double x = radians;
    double result = x;
    double term = x;
    for (int i = 1; i <= 7; i++) {
      term *= -x * x / ((2 * i) * (2 * i + 1));
      result += term;
    }
    return result;
  }

  @override
  bool shouldRepaint(_WaveCustomPainter old) => old.progress != progress;
}
