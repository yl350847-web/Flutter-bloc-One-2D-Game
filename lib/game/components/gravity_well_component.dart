import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../star_core_game.dart';

class GravityWellComponent extends PositionComponent
    with HasGameReference<StarCoreGame> {
  GravityWellComponent({
    required Vector2 startPosition,
    required this.radius,
    required this.duration,
    required this.damagePerTick,
    required this.pullStrength,
    required this.explosionDamage,
  }) : super(
         position: startPosition,
         size: Vector2.all(radius * 2),
         anchor: Anchor.center,
       );

  double radius;
  final double duration;
  final int damagePerTick;
  final double pullStrength;
  final int explosionDamage;

  double _life = 0;
  double _tickTimer = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _life += dt;
    _tickTimer += dt;

    for (final enemy in game.activeEnemies) {
      final toCenter = position - enemy.position;
      final distance = toCenter.length;
      if (distance > radius || distance == 0) {
        continue;
      }

      enemy.position += toCenter.normalized() * pullStrength * dt;
    }

    if (_tickTimer >= 0.35) {
      _tickTimer = 0;
      for (final enemy in game.activeEnemies) {
        if (enemy.position.distanceTo(position) <= radius) {
          enemy.receiveDamage(damagePerTick);
        }
      }
    }

    if (_life >= duration) {
      if (explosionDamage > 0) {
        for (final enemy in game.activeEnemies) {
          if (enemy.position.distanceTo(position) <= radius * 1.1) {
            enemy.receiveDamage(explosionDamage);
          }
        }
      }
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()..color = const Color(0x55286AF0),
    );
    canvas.drawCircle(
      Offset.zero,
      radius * 0.45,
      Paint()..color = const Color(0xFF07111E),
    );
  }
}
