import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../star_core_game.dart';

enum PickupType { experienceCrystal, medkit }

class PickupComponent extends PositionComponent
    with HasGameReference<StarCoreGame> {
  PickupComponent({
    required Vector2 startPosition,
    required this.type,
    required this.amount,
  }) : super(
         position: startPosition,
         size: Vector2.all(type == PickupType.medkit ? 20 : 16),
         anchor: Anchor.center,
       );

  final PickupType type;
  final int amount;

  Vector2 _driftVelocity = Vector2.zero();
  double _life = 0;

  @override
  Future<void> onLoad() async {
    final angle = game.random.nextDouble() * math.pi * 2;
    _driftVelocity = Vector2(math.cos(angle), math.sin(angle)) * 22;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!game.isSessionActive) {
      return;
    }

    _life += dt;
    if (_life <= 0.25) {
      position += _driftVelocity * dt;
      _driftVelocity *= 0.94;
    }

    final toPlayer = game.player.position - position;
    final distance = toPlayer.length;
    if (distance == 0) {
      game.collectPickup(this);
      return;
    }

    final attractRadius = type == PickupType.experienceCrystal
        ? game.pickupAttractRadius
        : math.max(72, game.pickupAttractRadius * 0.7);
    if (distance <= attractRadius) {
      position += toPlayer.normalized() * math.max(120, 180 - distance * 0.4) * dt;
    }

    if (distance <= game.player.size.x * 0.65) {
      game.collectPickup(this);
    }
  }

  @override
  void render(Canvas canvas) {
    switch (type) {
      case PickupType.experienceCrystal:
        final paint = Paint()..color = const Color(0xFF67B7FF);
        final path = Path()
          ..moveTo(0, -8)
          ..lineTo(7, 0)
          ..lineTo(0, 8)
          ..lineTo(-7, 0)
          ..close();
        canvas.drawPath(path, paint);
      case PickupType.medkit:
        final basePaint = Paint()..color = const Color(0xFFE85D75);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 18, height: 18),
            const Radius.circular(4),
          ),
          basePaint,
        );
        final crossPaint = Paint()
          ..color = const Color(0xFFF8F9FA)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(const Offset(-4, 0), const Offset(4, 0), crossPaint);
        canvas.drawLine(const Offset(0, -4), const Offset(0, 4), crossPaint);
    }
  }
}
