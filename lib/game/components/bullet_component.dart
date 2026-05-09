import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../star_core_game.dart';
import 'enemy_component.dart';

class BulletComponent extends PositionComponent
    with HasGameReference<StarCoreGame>, CollisionCallbacks {
  BulletComponent({
    required Vector2 startPosition,
    required this.velocity,
    this.damage = 1,
    this.pierce = 0,
    this.visualRadius = radius,
    this.color = const Color(0xFF69D2E7),
  }) : super(
         position: startPosition,
         size: Vector2.all(visualRadius * 2),
         anchor: Anchor.center,
       );

  static const double radius = 5;
  static const double maxLifetime = 2.2;

  final Vector2 velocity;
  final int damage;
  int pierce;
  final double visualRadius;
  final Color color;
  double _life = 0;
  final Set<EnemyComponent> _hitEnemies = <EnemyComponent>{};

  @override
  Future<void> onLoad() async {
    await add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
    _life += dt;

    if (_life >= maxLifetime || !game.isInsideArena(position, margin: 24)) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is! EnemyComponent || _hitEnemies.contains(other)) {
      return;
    }

    _hitEnemies.add(other);
    other.receiveDamage(damage);
    if (pierce > 0) {
      pierce -= 1;
      return;
    }

    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(Offset.zero, visualRadius, Paint()..color = color);
  }
}
