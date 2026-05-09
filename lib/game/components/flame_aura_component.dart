import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../star_core_game.dart';

class FlameAuraComponent extends PositionComponent
    with HasGameReference<StarCoreGame> {
  FlameAuraComponent({
    required this.radius,
    required this.damagePerTick,
    required this.slowFactor,
    required this.enableBursts,
    required this.executeThreshold,
  }) : super(anchor: Anchor.center);

  double radius;
  final int damagePerTick;
  final double slowFactor;
  final bool enableBursts;
  final double executeThreshold;

  double _tickTimer = 0;
  double _burstTimer = 0;

  @override
  void update(double dt) {
    super.update(dt);
    position = game.player.position.clone();
    _tickTimer += dt;
    _burstTimer += dt;

    if (_tickTimer >= 0.35) {
      _tickTimer = 0;
      for (final enemy in game.activeEnemies) {
        final distance = enemy.position.distanceTo(position);
        if (distance <= radius) {
          if (slowFactor < 1) {
            enemy.applySlow(factor: slowFactor, duration: 0.5);
          }
          if (executeThreshold > 0 &&
              enemy.hitPoints <= math.max(1, (damagePerTick * executeThreshold).round())) {
            enemy.receiveDamage(999);
          } else {
            enemy.receiveDamage(damagePerTick);
          }
        }
      }
    }

    if (enableBursts && _burstTimer >= 1.6) {
      _burstTimer = 0;
      for (final enemy in game.activeEnemies) {
        if (enemy.position.distanceTo(position) <= radius * 1.2) {
          enemy.receiveDamage(math.max(2, damagePerTick));
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()..color = const Color(0x33FF6B35),
    );
    canvas.drawCircle(
      Offset.zero,
      radius * 0.78,
      Paint()
        ..color = const Color(0x55FF9F43)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }
}
