import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Subtle, slowly-shifting wave shapes for the active meeting
/// screen background. Purely decorative.
class WaveBackground extends StatefulWidget {
  const WaveBackground({super.key});

  @override
  State<WaveBackground> createState() => _WaveBackgroundState();
}

class _WaveBackgroundState extends State<WaveBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _WavePainter(progress: _controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _WavePainter extends CustomPainter {
  final double progress;

  _WavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    _drawWave(
      canvas,
      size,
      color: AppColors.gradientEnd.withOpacity(0.10),
      heightFactor: 0.92,
      phase: progress * 2 * math.pi,
    );
    _drawWave(
      canvas,
      size,
      color: AppColors.focused.withOpacity(0.08),
      heightFactor: 0.96,
      phase: progress * 2 * math.pi + 1.5,
    );
  }

  void _drawWave(
    Canvas canvas,
    Size size, {
    required Color color,
    required double heightFactor,
    required double phase,
  }) {
    final paint = Paint()..color = color;
    final path = Path();
    final baseHeight = size.height * heightFactor;
    const amplitude = 18.0;
    final waveLength = size.width;

    path.moveTo(0, size.height);
    path.lineTo(0, baseHeight);

    for (double x = 0; x <= size.width; x++) {
      final y = baseHeight +
          amplitude * math.sin(x / waveLength * 2 * math.pi + phase);
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
