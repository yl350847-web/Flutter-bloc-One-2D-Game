import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../star_core_game.dart';
import 'enemy_component.dart';

class KnifeProjectileComponent extends PositionComponent
    with HasGameReference<StarCoreGame>, CollisionCallbacks {
  KnifeProjectileComponent({
    required Vector2 startPosition,
    required Vector2 initialVelocity,
    required this.damage,
    required this.radius,
    required this.bouncesRemaining,
    required this.returnToPlayer,
  }) : _velocity = initialVelocity,
       super(
         position: startPosition,
         size: Vector2.all(radius * 2),
         anchor: Anchor.center,
       );

  final int damage;
  final double radius;
  int bouncesRemaining;
  final bool returnToPlayer;
  final Set<EnemyComponent> _damagedEnemies = <EnemyComponent>{};

  Vector2 _velocity;
  double _life = 0;
  bool _returning = false;

  @override
  Future<void> onLoad() async {
    await add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    _life += dt;

    if (returnToPlayer && _life >= 0.7) {
      _returning = true;
    }

    if (_returning) {
      final direction = game.player.position - position;
      if (direction.length2 > 1) {
        _velocity = direction.normalized() * 300;
      }
      if (position.distanceTo(game.player.position) <= game.player.size.x * 0.5) {
        removeFromParent();
      }
    }

    angle += dt * 12;
    position += _velocity * dt;
    if (_life >= 2.6 || !game.isInsideArena(position, margin: 64)) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is! EnemyComponent || _damagedEnemies.contains(other)) {
      return;
    }

    _damagedEnemies.add(other);
    other.receiveDamage(damage);

    if (bouncesRemaining > 0) {
      bouncesRemaining -= 1;
      final nextTarget = game.findNearestEnemy(
        position,
        maxDistance: 220,
        excluding: other,
      );
      if (nextTarget != null) {
        final nextDirection = nextTarget.position - position;
        if (nextDirection.length2 > 0) {
          _velocity = nextDirection.normalized() * 280;
          return;
        }
      }
    }

    if (returnToPlayer) {
      _returning = true;
      return;
    }

    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    canvas.rotate(angle + math.pi / 4);
    final paint = Paint()..color = const Color(0xFFE8F1FF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: radius * 0.9, height: radius * 2.6),
        const Radius.circular(3),
      ),
      paint,
    );
    canvas.restore();
  }
}
