import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedSpaceBackdrop extends StatefulWidget {
  const AnimatedSpaceBackdrop({
    super.key,
    this.showGrid = false,
    this.child,
  });

  final bool showGrid;
  final Widget? child;

  @override
  State<AnimatedSpaceBackdrop> createState() => _AnimatedSpaceBackdropState();
}

class _AnimatedSpaceBackdropState extends State<AnimatedSpaceBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_StarPoint> _stars;

  @override
  void initState() {
    super.initState();
    final random = math.Random(42);
    _stars = List<_StarPoint>.generate(
      44,
      (_) => _StarPoint(
        x: random.nextDouble(),
        y: random.nextDouble(),
        radius: 0.8 + random.nextDouble() * 2.2,
        opacity: 0.16 + random.nextDouble() * 0.54,
        speed: 0.3 + random.nextDouble() * 0.8,
      ),
    );
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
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
          painter: _SpaceBackdropPainter(
            progress: _controller.value,
            stars: _stars,
            showGrid: widget.showGrid,
          ),
          child: widget.child,
        );
      },
    );
  }
}

class _SpaceBackdropPainter extends CustomPainter {
  const _SpaceBackdropPainter({
    required this.progress,
    required this.stars,
    required this.showGrid,
  });

  final double progress;
  final List<_StarPoint> stars;
  final bool showGrid;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final backgroundPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF040A14),
          Color(0xFF0C1B2B),
          Color(0xFF08111F),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(rect);
    canvas.drawRect(rect, backgroundPaint);

    final glowCenterA = Offset(
      size.width * (0.18 + progress * 0.08),
      size.height * 0.16,
    );
    final glowCenterB = Offset(
      size.width * 0.82,
      size.height * (0.72 - progress * 0.06),
    );
    canvas.drawCircle(
      glowCenterA,
      size.shortestSide * 0.22,
      Paint()
        ..color = const Color(0x3336D1DC)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40),
    );
    canvas.drawCircle(
      glowCenterB,
      size.shortestSide * 0.26,
      Paint()
        ..color = const Color(0x22B37CFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 52),
    );

    final starPaint = Paint();
    for (final star in stars) {
      final shimmer =
          0.75 + 0.25 * math.sin((progress * 2 * math.pi * star.speed) + star.x * 9);
      final offset = Offset(star.x * size.width, star.y * size.height);
      starPaint.color = Colors.white.withValues(alpha: star.opacity * shimmer);
      canvas.drawCircle(offset, star.radius, starPaint);
    }

    if (showGrid) {
      final gridPaint = Paint()
        ..color = const Color(0x141D5B88)
        ..strokeWidth = 1;
      const step = 36.0;
      for (double x = 0; x <= size.width; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      }
      for (double y = 0; y <= size.height; y += step) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SpaceBackdropPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.showGrid != showGrid ||
        oldDelegate.stars != stars;
  }
}

class _StarPoint {
  const _StarPoint({
    required this.x,
    required this.y,
    required this.radius,
    required this.opacity,
    required this.speed,
  });

  final double x;
  final double y;
  final double radius;
  final double opacity;
  final double speed;
}
