import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Animated "Listening..." indicator: a gradient circle with
/// concentric ripples pulsing outward, and a centered play icon.
class PulseCircle extends StatefulWidget {
  final double size;

  const PulseCircle({super.key, this.size = 220});

  @override
  State<PulseCircle> createState() => _PulseCircleState();
}

class _PulseCircleState extends State<PulseCircle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 1.6,
      height: widget.size * 1.6,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              _ripple(delay: 0.0),
              _ripple(delay: 0.33),
              _ripple(delay: 0.66),
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.primaryGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.focused.withOpacity(0.35),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 56,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _ripple({required double delay}) {
    final t = (_controller.value + delay) % 1.0;
    final scale = widget.size / (widget.size * 1.6) + t * (1 - widget.size / (widget.size * 1.6));
    final opacity = (1 - t).clamp(0.0, 1.0) * 0.35;

    return Opacity(
      opacity: opacity,
      child: Container(
        width: widget.size * 1.6 * scale,
        height: widget.size * 1.6 * scale,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.focused, width: 2),
        ),
      ),
    );
  }
}
