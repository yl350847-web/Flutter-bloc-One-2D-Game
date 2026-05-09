import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../star_core_game.dart';
import 'enemy_component.dart';

class OrbitalSphereComponent extends PositionComponent
    with HasGameReference<StarCoreGame>, CollisionCallbacks {
  OrbitalSphereComponent({
    required this.index,
    required this.totalCount,
    required this.orbitRadius,
    required this.angularSpeed,
    required this.damage,
    required this.electricDamage,
  }) : super(
         size: Vector2.all(22),
         anchor: Anchor.center,
       );

  final int index;
  final int totalCount;
  final double orbitRadius;
  final double angularSpeed;
  final int damage;
  final int electricDamage;

  double _angle = 0;

  @override
  Future<void> onLoad() async {
    _angle = (index / totalCount) * 6.28318;
    position = game.player.position.clone();
    await add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    _angle += angularSpeed * dt;
    position = game.player.position +
        Vector2(orbitRadius, 0)..rotate(_angle);
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is! EnemyComponent) {
      return;
    }
    other.receiveDamage(damage);
    if (electricDamage > 0) {
      other.receiveDamage(electricDamage);
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(
      Offset.zero,
      size.x * 0.5,
      Paint()..color = const Color(0xFF9FD0FF),
    );
  }
}
