import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/assets/game_assets.dart';
import '../star_core_game.dart';

enum EnemyTier { normal, elite }

class EnemyComponent extends PositionComponent
    with HasGameReference<StarCoreGame>, CollisionCallbacks {
  EnemyComponent({
    required Vector2 startPosition,
    required this.moveSpeed,
    required this.hitPoints,
    this.tier = EnemyTier.normal,
  }) : super(
         position: startPosition,
         size: Vector2.all(_radiusFor(tier) * 2),
         anchor: Anchor.center,
       );

  static const double radius = 16;

  double moveSpeed;
  int hitPoints;
  final EnemyTier tier;
  double _slowFactor = 1;
  double _slowTimer = 0;
  double _stunTimer = 0;
  SpriteComponent? _spriteComponent;

  static double _radiusFor(EnemyTier tier) {
    return tier == EnemyTier.elite ? 24 : radius;
  }

  double get visualRadius => _radiusFor(tier);
  int get contactDamage => tier == EnemyTier.elite ? 18 : 12;
  bool get isElite => tier == EnemyTier.elite;
  String get _spriteAsset {
    if (isElite) {
      return GameAssets.eliteUnit;
    }
    return (position.x + position.y).round().isEven
        ? GameAssets.enemyUnitA
        : GameAssets.enemyUnitB;
  }

  @override
  Future<void> onLoad() async {
    await add(CircleHitbox());
    _spriteComponent = SpriteComponent(
      sprite: await Sprite.load(_spriteAsset),
      size: Vector2.all(visualRadius * 2.2),
      anchor: Anchor.center,
    );
    await add(_spriteComponent!);
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (!game.isSessionActive) {
      return;
    }

    _slowTimer = math.max(0, _slowTimer - dt);
    _stunTimer = math.max(0, _stunTimer - dt);
    if (_slowTimer <= 0) {
      _slowFactor = 1;
    }
    if (_stunTimer > 0) {
      return;
    }

    final direction = game.player.position - position;
    if (direction.length2 > 0.001) {
      position += direction.normalized() * moveSpeed * _slowFactor * dt;
    }
  }

  void receiveDamage(int amount) {
    if (isRemoving) {
      return;
    }

    hitPoints -= amount;
    if (hitPoints <= 0) {
      game.onEnemyDefeated(this);
      removeFromParent();
    }
  }

  void applySlow({required double factor, required double duration}) {
    _slowFactor = math.min(_slowFactor, factor);
    _slowTimer = math.max(_slowTimer, duration);
  }

  void applyStun(double duration) {
    _stunTimer = math.max(_stunTimer, duration);
  }

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(
      Offset.zero,
      visualRadius + 2,
      Paint()
        ..color = isElite ? const Color(0x44B37CFF) : const Color(0x33FF6B6B),
    );

    canvas.drawCircle(
      Offset.zero,
      visualRadius + 6,
      Paint()
        ..color = isElite ? const Color(0x55D6B4FF) : const Color(0x22FF9EA1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    if (isElite) {
      canvas.drawCircle(
        Offset.zero,
        visualRadius + 3,
        Paint()
          ..color = const Color(0x55D6B4FF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }
}
