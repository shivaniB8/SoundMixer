import 'dart:math' as math;

import 'package:flutter/material.dart';

class WaveformWidget extends StatefulWidget {
  final bool isActive;
  final Color color;
  final double height;

  const WaveformWidget({
    super.key,
    required this.isActive,
    required this.color,
    this.height = 28,
  });

  @override
  State<WaveformWidget> createState() => _WaveformWidgetState();
}

class _WaveformWidgetState extends State<WaveformWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    if (widget.isActive) _controller.repeat();
  }

  @override
  void didUpdateWidget(WaveformWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.repeat();
      } else {
        _controller.animateTo(0, duration: const Duration(milliseconds: 400));
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) => CustomPaint(
          painter: _WaveformPainter(
            phase: _controller.value * 2 * math.pi,
            color: widget.color,
            isActive: widget.isActive,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final double phase;
  final Color color;
  final bool isActive;

  const _WaveformPainter({
    required this.phase,
    required this.color,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const barCount = 22;
    const gap = 2.0;
    final barWidth = (size.width - gap * (barCount - 1)) / barCount;
    final maxH = size.height;

    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = isActive ? color : color.withValues(alpha: 0.25);

    for (int i = 0; i < barCount; i++) {
      final x = i * (barWidth + gap);
      double h;
      if (isActive) {
        final w1 = math.sin(phase + i * 0.45) * 0.5 + 0.5;
        final w2 = math.sin(phase * 1.4 + i * 0.3 + 1.2) * 0.5 + 0.5;
        h = maxH * (0.12 + w1 * 0.52 + w2 * 0.30);
      } else {
        h = maxH * 0.12;
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, maxH - h, barWidth, h),
          const Radius.circular(2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      phase != old.phase || isActive != old.isActive || color != old.color;
}
