import 'dart:math' as math;

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/assets/game_assets.dart';
import '../star_core_game.dart';
import 'enemy_component.dart';

class PlayerComponent extends PositionComponent
    with HasGameReference<StarCoreGame>, CollisionCallbacks {
  PlayerComponent({required Vector2 startPosition})
    : super(
        position: startPosition,
        size: Vector2.all(radius * 2),
        anchor: Anchor.center,
      );

  static const double radius = 18;

  double moveSpeed = 220;
  int maxHealth = 100;
  int currentHealth = 100;
  double _attackCooldown = 0;
  double _hitInvulnerability = 0;
  SpriteComponent? _spriteComponent;

  @override
  Future<void> onLoad() async {
    await add(CircleHitbox());
    _spriteComponent = SpriteComponent(
      sprite: await Sprite.load(GameAssets.playerUnit),
      size: Vector2.all(radius * 2.4),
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

    _attackCooldown = math.max(0, _attackCooldown - dt);
    _hitInvulnerability = math.max(0, _hitInvulnerability - dt);

    final direction = game.movementInput;
    if (direction.length2 > 0.001) {
      position += direction.normalized() * moveSpeed * dt;
    }

    position.x = position.x.clamp(radius, game.size.x - radius);
    position.y = position.y.clamp(radius, game.size.y - radius);

    if (_attackCooldown <= 0) {
      game.fireAutoShot();
      _attackCooldown = game.playerAttackInterval;
    }
  }

  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);

    if (_hitInvulnerability > 0 || other is! EnemyComponent) {
      return;
    }

    _hitInvulnerability = 0.7;
    takeDamage(other.contactDamage);
  }

  void takeDamage(int amount) {
    if (currentHealth <= 0) {
      return;
    }

    final actualDamage = game.handlePlayerIncomingDamage(amount);
    if (actualDamage <= 0) {
      game.onPlayerHealthUpdated(currentHealth, maxHealth);
      return;
    }

    currentHealth = math.max(0, currentHealth - actualDamage);
    game.onPlayerHealthUpdated(currentHealth, maxHealth);

    if (currentHealth <= 0) {
      if (!game.tryPreventFatalDamage()) {
        game.onPlayerDied();
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.drawCircle(
      Offset.zero,
      radius + 2,
      Paint()
        ..color = _hitInvulnerability > 0
            ? const Color(0x55FFC857)
            : const Color(0x4069D2E7),
    );
    canvas.drawCircle(
      Offset.zero,
      radius + 6,
      Paint()
        ..color = const Color(0x224ED9FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }
}
