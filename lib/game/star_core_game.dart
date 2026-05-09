import 'dart:async';
import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../features/game/bloc/game_session_bloc.dart';
import '../features/game/data/upgrade_catalog.dart';
import '../features/game/model/upgrade_choice.dart';
import 'components/background_grid_component.dart';
import 'components/bullet_component.dart';
import 'components/enemy_component.dart';
import 'components/flame_aura_component.dart';
import 'components/gravity_well_component.dart';
import 'components/knife_projectile_component.dart';
import 'components/orbital_sphere_component.dart';
import 'components/player_component.dart';
import 'components/pickup_component.dart';
import 'models/game_snapshot.dart';

class StarCoreGame extends FlameGame with HasCollisionDetection {
  StarCoreGame({
    required this.sessionBloc,
    required this.showTouchControls,
    this.initialSnapshot,
    this.onSnapshotChanged,
    this.onSessionFinished,
  });

  final GameSessionBloc sessionBloc;
  final bool showTouchControls;
  final GameSnapshot? initialSnapshot;
  final ValueChanged<GameSnapshot>? onSnapshotChanged;
  final VoidCallback? onSessionFinished;

  late final PlayerComponent player;
  JoystickComponent? joystick;

  final math.Random _random = math.Random();
  final List<EnemyComponent> _enemies = [];
  final List<OrbitalSphereComponent> _orbitalSpheres = [];
  final List<PickupComponent> _pickups = [];
  final Vector2 _keyboardMovement = Vector2.zero();
  final Vector2 _lastMovementDirection = Vector2(0, -1);
  final Map<String, int> _upgradeLevels = <String, int>{};
  List<UpgradeChoice> _pendingUpgradeChoices = const <UpgradeChoice>[];

  FlameAuraComponent? _flameAura;

  double _enemySpawnTimer = 0;
  double _eliteSpawnTimer = 0;
  double _elapsedAccumulator = 0;
  double _regenAccumulator = 0;
  double _knifeAttackTimer = 0;
  double _gravityCannonTimer = 0;
  double _comboFrenzyTimer = 0;
  double _temporaryInvulnerability = 0;
  double _tacticalShieldTimer = 0;
  double _orbShieldCooldown = 0;
  double _phaseFrenzyTimer = 0;
  int _elapsedSeconds = 0;
  int _score = 0;
  int _defeatedEnemies = 0;
  int _level = 1;
  int _experience = 0;
  int _experienceToNextLevel = 40;
  double _skillCooldown = 0;
  int _reportedSkillCooldown = 0;
  bool _isGameOver = false;
  bool _isLoaded = false;
  bool _reviveConsumed = false;
  int _comboFrenzyStacks = 0;

  int _pulseEmitterCount = 1;
  int _pulsePierce = 0;
  int _pulseBaseDamage = 4;
  double _pulseRadius = 5;
  Color _pulseColor = const Color(0xFF69D2E7);

  int _knifeCount = 0;
  int _knifeBaseDamage = 4;
  int _knifeBounceCount = 0;
  double _knifeRadius = 10;
  double _knifeInterval = 2.2;
  bool _knifeReturns = false;

  int _gravityBaseDamage = 0;
  int _gravityExplosionDamage = 0;
  double _gravityCooldown = 6;
  double _gravityDuration = 3;
  double _gravityRadius = 60;
  double _gravityPullStrength = 48;

  int _orbDamage = 0;
  int _orbElectricDamage = 0;
  int _orbCount = 0;
  double _orbRadius = 72;

  int _flameDamage = 0;
  double _flameRadius = 0;
  double _flameSlowFactor = 1;
  bool _flameEnableBursts = false;
  double _flameExecuteThreshold = 0;

  double _playerAttackInterval = 0.45;
  double _activeSkillCooldown = 8;
  String? _activeSkillId;

  double _damageMultiplier = 1;
  double _fireRateBonus = 0;
  double _damageReduction = 0;
  double _regenerationPerSecond = 0;
  double _experienceGainMultiplier = 1;
  double _medkitDropChance = 0;
  double _pickupAttractRadius = 96;
  bool _reviveAvailable = false;
  bool _voidEchoEnabled = false;
  bool _greedContractEnabled = false;
  bool _comboFrenzyEnabled = false;
  bool _tacticalShieldEnabled = false;
  bool _orbShieldEnabled = false;

  bool get isSessionActive =>
      _isLoaded &&
      !_isGameOver &&
      sessionBloc.state.phase == SessionPhase.running;
  bool get isPaused => sessionBloc.state.phase == SessionPhase.paused;
  double get playerAttackInterval =>
      _playerAttackInterval / _effectiveFireRateMultiplier;
  math.Random get random => _random;
  double get pickupAttractRadius => _pickupAttractRadius;
  List<EnemyComponent> get activeEnemies =>
      _enemies.where((enemy) => enemy.isMounted && !enemy.isRemoving).toList();
  List<PickupComponent> get activePickups => _pickups
      .where((pickup) => pickup.isMounted && !pickup.isRemoving)
      .toList();

  @override
  Color backgroundColor() => const Color(0xFF08111F);

  @override
  FutureOr<void> onLoad() async {
    await super.onLoad();
    images.prefix = '';

    await add(BackgroundGridComponent()..size = size);

    final startPosition = initialSnapshot == null
        ? size / 2
        : Vector2(initialSnapshot!.playerX, initialSnapshot!.playerY);
    player = PlayerComponent(startPosition: startPosition);
    await add(player);

    if (showTouchControls) {
      joystick = JoystickComponent(
        knob: CircleComponent(
          radius: 18,
          paint: Paint()..color = const Color(0xFF69D2E7),
        ),
        background: CircleComponent(
          radius: 38,
          paint: Paint()..color = const Color(0x553B5F7D),
        ),
        margin: const EdgeInsets.only(left: 28, bottom: 28),
      );
      await add(joystick!);
    }

    _hydrateOrStartSession();
    _isLoaded = true;
    _publishSnapshot();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    for (final background in children.whereType<BackgroundGridComponent>()) {
      background.size = size;
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    _temporaryInvulnerability = math.max(0, _temporaryInvulnerability - dt);
    _tacticalShieldTimer = math.max(0, _tacticalShieldTimer - dt);
    _orbShieldCooldown = math.max(0, _orbShieldCooldown - dt);
    _phaseFrenzyTimer = math.max(0, _phaseFrenzyTimer - dt);
    _comboFrenzyTimer = math.max(0, _comboFrenzyTimer - dt);
    if (_comboFrenzyTimer <= 0) {
      _comboFrenzyStacks = 0;
    }

    final liveMovement = movementInput;
    if (liveMovement.length2 > 0.001) {
      _lastMovementDirection.setFrom(liveMovement.normalized());
    }

    if (!isSessionActive) {
      return;
    }

    _enemySpawnTimer += dt;
    _eliteSpawnTimer += dt;
    _elapsedAccumulator += dt;
    _knifeAttackTimer += dt;
    _gravityCannonTimer += dt;

    if (_enemySpawnTimer >= 1.1) {
      _enemySpawnTimer = 0;
      spawnEnemy();
    }

    if (_elapsedSeconds >= 18 &&
        _eliteSpawnTimer >= 22 &&
        activeEnemies.where((enemy) => enemy.isElite).isEmpty) {
      _eliteSpawnTimer = 0;
      spawnEnemy(isElite: true);
    }

    while (_elapsedAccumulator >= 1) {
      _elapsedAccumulator -= 1;
      _elapsedSeconds += 1;
      sessionBloc.add(GameElapsedChanged(_elapsedSeconds));
    }

    if (_skillCooldown > 0) {
      _skillCooldown = math.max(0, _skillCooldown - dt);
      final seconds = _skillCooldown.ceil();
      if (seconds != _reportedSkillCooldown) {
        _reportedSkillCooldown = seconds;
        sessionBloc.add(SkillCooldownChanged(seconds));
        _publishSnapshot();
      }
    }

    if (_regenerationPerSecond > 0 && player.currentHealth < player.maxHealth) {
      _regenAccumulator += dt * _regenerationPerSecond;
      if (_regenAccumulator >= 1) {
        final heal = _regenAccumulator.floor();
        _regenAccumulator -= heal;
        player.currentHealth = math.min(
          player.maxHealth,
          player.currentHealth + heal,
        );
        onPlayerHealthUpdated(player.currentHealth, player.maxHealth);
      }
    }

    if (_knifeCount > 0 &&
        _knifeAttackTimer >= _knifeInterval / _effectiveFireRateMultiplier) {
      _knifeAttackTimer = 0;
      _spawnQuantumKnives();
    }

    if (_gravityBaseDamage > 0 && _gravityCannonTimer >= _gravityCooldown) {
      _gravityCannonTimer = 0;
      _spawnGravityWell();
    }
  }

  void _hydrateOrStartSession() {
    final snapshot = initialSnapshot;
    if (snapshot == null) {
      _upgradeLevels['pulse_gun'] = 1;
      _recalculatePlayerStats();
      sessionBloc.add(GameSessionStarted(maxHealth: player.maxHealth));
      _publishExperienceState();
      sessionBloc.add(
        PlayerHealthChanged(
          currentHealth: player.currentHealth,
          maxHealth: player.maxHealth,
        ),
      );
      sessionBloc.add(const GameResumed());
      return;
    }

    _score = snapshot.score;
    _elapsedSeconds = snapshot.elapsedSeconds;
    _defeatedEnemies = snapshot.defeatedEnemies;
    _level = snapshot.level;
    _experience = snapshot.experience;
    _experienceToNextLevel = snapshot.experienceToNextLevel;
    _skillCooldown = snapshot.skillCooldownSeconds.toDouble();
    _reportedSkillCooldown = snapshot.skillCooldownSeconds;
    _activeSkillId = snapshot.activeSkillId;
    _upgradeLevels
      ..clear()
      ..addAll(snapshot.upgradeLevels);
    if (!_upgradeLevels.containsKey('pulse_gun')) {
      _upgradeLevels['pulse_gun'] = 1;
    }
    _pendingUpgradeChoices = List<UpgradeChoice>.from(snapshot.pendingChoices);

    _recalculatePlayerStats();
    player.currentHealth = math.min(snapshot.playerHealth, player.maxHealth);
    player.position = Vector2(snapshot.playerX, snapshot.playerY);

    sessionBloc.add(GameSessionStarted(maxHealth: player.maxHealth));
    _publishExperienceState();
    sessionBloc.add(
      PlayerHealthChanged(
        currentHealth: player.currentHealth,
        maxHealth: player.maxHealth,
      ),
    );
    sessionBloc.add(
      GameScoreChanged(score: _score, defeatedEnemies: _defeatedEnemies),
    );
    sessionBloc.add(GameElapsedChanged(_elapsedSeconds));
    sessionBloc.add(SkillCooldownChanged(_reportedSkillCooldown));
    if (snapshot.isLevelUpPending && _pendingUpgradeChoices.isNotEmpty) {
      sessionBloc.add(LevelUpChoicesPresented(_pendingUpgradeChoices));
      pauseEngine();
    } else {
      sessionBloc.add(const GameResumed());
    }

    for (final enemySnapshot in snapshot.enemies) {
      final enemy = EnemyComponent(
        startPosition: Vector2(enemySnapshot.x, enemySnapshot.y),
        moveSpeed: enemySnapshot.moveSpeed,
        hitPoints: enemySnapshot.hitPoints,
        tier: enemySnapshot.isElite ? EnemyTier.elite : EnemyTier.normal,
      );
      _enemies.add(enemy);
      add(enemy);
    }

    for (final pickupSnapshot in snapshot.pickups) {
      final pickup = PickupComponent(
        startPosition: Vector2(pickupSnapshot.x, pickupSnapshot.y),
        type: pickupSnapshot.type == 'medkit'
            ? PickupType.medkit
            : PickupType.experienceCrystal,
        amount: pickupSnapshot.amount,
      );
      _pickups.add(pickup);
      add(pickup);
    }
  }

  void spawnEnemy({bool isElite = false}) {
    if (_isGameOver || size.x == 0 || size.y == 0) {
      return;
    }

    final spawn = _spawnPointAtEdge();
    final baseHealth = 10 + (_elapsedSeconds ~/ 20);
    final enemy = EnemyComponent(
      startPosition: spawn,
      moveSpeed:
          (isElite ? 92 : 80) + _random.nextDouble() * (isElite ? 26 : 45),
      hitPoints: isElite ? (baseHealth * 4) + 20 : baseHealth,
      tier: isElite ? EnemyTier.elite : EnemyTier.normal,
    );
    _enemies.add(enemy);
    add(enemy);
  }

  Vector2 _spawnPointAtEdge() {
    final side = _random.nextInt(4);
    return switch (side) {
      0 => Vector2(_random.nextDouble() * size.x, -20),
      1 => Vector2(size.x + 20, _random.nextDouble() * size.y),
      2 => Vector2(_random.nextDouble() * size.x, size.y + 20),
      _ => Vector2(-20, _random.nextDouble() * size.y),
    };
  }

  void fireAutoShot() {
    if (_isGameOver) {
      return;
    }

    final target = findNearestEnemy(player.position, maxDistance: 320);
    if (target == null) {
      return;
    }

    final baseDirection = (target.position - player.position).normalized();
    final emitterAngles = _pulseEmitterAngles(_pulseEmitterCount);

    for (final offset in emitterAngles) {
      final direction = baseDirection.clone()..rotate(offset);
      _spawnPulse(direction);
    }

    if (_voidEchoEnabled && _random.nextDouble() <= 0.05) {
      _spawnPulse(baseDirection);
    }
  }

  List<double> _pulseEmitterAngles(int count) {
    return switch (count) {
      1 => const [0],
      2 => const [-0.12, 0.12],
      _ => const [-0.18, 0, 0.18],
    };
  }

  void _spawnPulse(Vector2 direction) {
    add(
      BulletComponent(
        startPosition: player.position.clone(),
        velocity: direction * 340,
        damage: _scaledDamage(_pulseBaseDamage),
        pierce: _pulsePierce,
        visualRadius: _pulseRadius,
        color: _pulseColor,
      ),
    );
  }

  void _spawnQuantumKnives() {
    for (int i = 0; i < _knifeCount; i++) {
      final angle = _random.nextDouble() * math.pi * 2;
      final direction = Vector2(math.cos(angle), math.sin(angle));
      add(
        KnifeProjectileComponent(
          startPosition: player.position.clone(),
          initialVelocity: direction * 280,
          damage: _scaledDamage(_knifeBaseDamage),
          radius: _knifeRadius,
          bouncesRemaining: _knifeBounceCount,
          returnToPlayer: _knifeReturns,
        ),
      );
    }
  }

  void _spawnGravityWell() {
    final target = findNearestEnemy(player.position, maxDistance: 420);
    final targetPosition =
        target?.position.clone() ??
        (player.position + (_lastMovementDirection.clone() * 120));
    add(
      GravityWellComponent(
        startPosition: targetPosition,
        radius: _gravityRadius,
        duration: _gravityDuration,
        damagePerTick: _scaledDamage(_gravityBaseDamage),
        pullStrength: _gravityPullStrength,
        explosionDamage: _scaledDamage(_gravityExplosionDamage),
      ),
    );
  }

  EnemyComponent? findNearestEnemy(
    Vector2 from, {
    double maxDistance = double.infinity,
    EnemyComponent? excluding,
  }) {
    EnemyComponent? result;
    double bestDistance = maxDistance;

    for (final enemy in _enemies) {
      if (!enemy.isMounted || enemy.isRemoving || identical(enemy, excluding)) {
        continue;
      }
      final distance = enemy.position.distanceTo(from);
      if (distance < bestDistance) {
        bestDistance = distance;
        result = enemy;
      }
    }

    return result;
  }

  Vector2 get movementInput {
    final input = _keyboardMovement.clone();
    final touchDelta = joystick?.relativeDelta;
    if (touchDelta != null && touchDelta.length2 > 0.001) {
      input.add(touchDelta);
    }
    if (input.length2 > 1) {
      input.normalize();
    }
    return input;
  }

  void setKeyboardMovement(Vector2 value) {
    _keyboardMovement.setFrom(value);
  }

  bool isInsideArena(Vector2 point, {double margin = 0}) {
    return point.x >= -margin &&
        point.y >= -margin &&
        point.x <= size.x + margin &&
        point.y <= size.y + margin;
  }

  void onEnemyDefeated(EnemyComponent enemy) {
    _enemies.remove(enemy);
    _score += enemy.isElite ? 45 : 10;
    _defeatedEnemies += 1;
    sessionBloc.add(
      GameScoreChanged(score: _score, defeatedEnemies: _defeatedEnemies),
    );

    if (_comboFrenzyEnabled) {
      _comboFrenzyStacks = math.min(50, _comboFrenzyStacks + 1);
      _comboFrenzyTimer = 5;
    }

    if (_medkitDropChance > 0 && _random.nextDouble() <= _medkitDropChance) {
      _spawnPickup(enemy.position.clone(), type: PickupType.medkit, amount: 16);
    }
    if (enemy.isElite && _random.nextDouble() <= 0.35) {
      _spawnPickup(
        enemy.position.clone() + Vector2(18, -10),
        type: PickupType.medkit,
        amount: 24,
      );
    }

    if (_tacticalShieldEnabled && _defeatedEnemies % 10 == 0) {
      _tacticalShieldTimer = 5;
    }

    final crystalValue = enemy.isElite ? 48 : 14;
    final clusterCount = enemy.isElite ? 4 : 2;
    _dropExperienceCrystals(
      enemy.position.clone(),
      totalAmount: (crystalValue * _experienceGainMultiplier).round(),
      count: clusterCount,
    );
    _publishSnapshot();
  }

  void _dropExperienceCrystals(
    Vector2 origin, {
    required int totalAmount,
    required int count,
  }) {
    final baseAmount = totalAmount ~/ count;
    int remainder = totalAmount % count;
    for (int i = 0; i < count; i++) {
      final angle = (math.pi * 2 / count) * i;
      final offset = Vector2(math.cos(angle), math.sin(angle)) * 10;
      final amount = baseAmount + (remainder > 0 ? 1 : 0);
      if (remainder > 0) {
        remainder -= 1;
      }
      _spawnPickup(
        origin + offset,
        type: PickupType.experienceCrystal,
        amount: math.max(1, amount),
      );
    }
  }

  void _spawnPickup(
    Vector2 position, {
    required PickupType type,
    required int amount,
  }) {
    final pickup = PickupComponent(
      startPosition: position,
      type: type,
      amount: amount,
    );
    _pickups.add(pickup);
    add(pickup);
  }

  void collectPickup(PickupComponent pickup) {
    if (pickup.isRemoving) {
      return;
    }

    _pickups.remove(pickup);
    switch (pickup.type) {
      case PickupType.experienceCrystal:
        gainExperience(pickup.amount);
      case PickupType.medkit:
        player.currentHealth = math.min(
          player.maxHealth,
          player.currentHealth + pickup.amount,
        );
        onPlayerHealthUpdated(player.currentHealth, player.maxHealth);
    }
    pickup.removeFromParent();
    _publishSnapshot();
  }

  int handlePlayerIncomingDamage(int amount) {
    if (_temporaryInvulnerability > 0 || _tacticalShieldTimer > 0) {
      return 0;
    }

    if (_orbShieldEnabled && _orbShieldCooldown <= 0) {
      _orbShieldCooldown = 8;
      return 0;
    }

    final reduced = (amount * (1 - _damageReduction)).round();
    return math.max(1, reduced);
  }

  bool tryPreventFatalDamage() {
    if (_reviveAvailable && !_reviveConsumed) {
      _reviveConsumed = true;
      player.currentHealth = 1;
      _temporaryInvulnerability = 3;
      onPlayerHealthUpdated(player.currentHealth, player.maxHealth);
      return true;
    }
    return false;
  }

  void onPlayerHealthUpdated(int currentHealth, int maxHealth) {
    sessionBloc.add(
      PlayerHealthChanged(currentHealth: currentHealth, maxHealth: maxHealth),
    );
    _publishSnapshot();
  }

  void onPlayerDied() {
    if (_isGameOver) {
      return;
    }

    _isGameOver = true;
    pauseEngine();
    sessionBloc.add(const GameOverTriggered());
    onSessionFinished?.call();
  }

  void activateNovaSkill() {
    if (_isGameOver ||
        isPaused ||
        sessionBloc.state.phase == SessionPhase.levelUp) {
      return;
    }

    switch (_activeSkillId) {
      case 'phase_blink':
        _activatePhaseBlink();
        break;
      case 'orbital_laser':
        _activateOrbitalLaser();
        break;
      default:
        _activateFallbackNova();
        break;
    }
  }

  void _activateFallbackNova() {
    if (_skillCooldown > 0) {
      return;
    }

    _skillCooldown = _activeSkillCooldown;
    _reportedSkillCooldown = _skillCooldown.ceil();
    sessionBloc.add(SkillCooldownChanged(_reportedSkillCooldown));

    for (final enemy in activeEnemies) {
      if (enemy.position.distanceTo(player.position) <= 150) {
        enemy.receiveDamage(999);
      }
    }
    _publishSnapshot();
  }

  void _activatePhaseBlink() {
    if (_skillCooldown > 0) {
      return;
    }

    final level = _upgradeLevels['phase_blink'] ?? 0;
    if (level <= 0) {
      _activateFallbackNova();
      return;
    }

    _skillCooldown = level >= 3 ? 3.5 : 5;
    _reportedSkillCooldown = _skillCooldown.ceil();
    sessionBloc.add(SkillCooldownChanged(_reportedSkillCooldown));

    final direction = _lastMovementDirection.clone();
    final start = player.position.clone();
    final distance = level >= 3 ? 170.0 : 140.0;
    final target = start + (direction * distance);
    player.position.x = target.x.clamp(
      PlayerComponent.radius,
      size.x - PlayerComponent.radius,
    );
    player.position.y = target.y.clamp(
      PlayerComponent.radius,
      size.y - PlayerComponent.radius,
    );

    for (final enemy in activeEnemies) {
      final distanceToEnd = enemy.position.distanceTo(player.position);
      if (level >= 4) {
        final distanceToPath = _distanceToSegment(
          start,
          player.position,
          enemy.position,
        );
        if (distanceToPath <= 36) {
          enemy.applyStun(1);
        }
      }
      if (level >= 2 && distanceToEnd <= 56) {
        enemy.receiveDamage(_scaledDamage(10));
      }
    }

    if (level >= 5) {
      _phaseFrenzyTimer = 3;
    }

    _publishSnapshot();
  }

  double _distanceToSegment(Vector2 a, Vector2 b, Vector2 point) {
    final ab = b - a;
    final ap = point - a;
    final projection = ap.dot(ab) / math.max(ab.length2, 0.0001);
    final t = projection.clamp(0.0, 1.0).toDouble();
    final closest = a + (ab * t);
    return closest.distanceTo(point);
  }

  void _activateOrbitalLaser() {
    if (_skillCooldown > 0) {
      return;
    }

    final level = _upgradeLevels['orbital_laser'] ?? 0;
    if (level <= 0) {
      _activateFallbackNova();
      return;
    }

    _skillCooldown = _activeSkillCooldown;
    _reportedSkillCooldown = _skillCooldown.ceil();
    sessionBloc.add(SkillCooldownChanged(_reportedSkillCooldown));

    final strikes = level >= 2 ? 5 : 3;
    final radius = level >= 3 ? 70.0 : 50.0;
    final damage = level >= 4 ? 16 : 12;

    for (int i = 0; i < strikes; i++) {
      final targetEnemy = level >= 4
          ? findNearestEnemy(player.position, maxDistance: 600)
          : (activeEnemies.isEmpty
                ? null
                : activeEnemies[_random.nextInt(activeEnemies.length)]);
      final center =
          targetEnemy?.position.clone() ??
          Vector2(_random.nextDouble() * size.x, _random.nextDouble() * size.y);

      for (final enemy in activeEnemies) {
        if (enemy.position.distanceTo(center) <= radius) {
          enemy.receiveDamage(_scaledDamage(damage));
        }
      }

      if (level >= 5) {
        add(
          GravityWellComponent(
            startPosition: center,
            radius: 42,
            duration: 1.4,
            damagePerTick: _scaledDamage(2),
            pullStrength: 0,
            explosionDamage: 0,
          ),
        );
      }
    }

    _publishSnapshot();
  }

  void pauseSession() {
    if (_isGameOver ||
        isPaused ||
        sessionBloc.state.phase == SessionPhase.levelUp) {
      return;
    }

    pauseEngine();
    sessionBloc.add(const GamePaused());
    _publishSnapshot();
  }

  void resumeSession() {
    if (_isGameOver || sessionBloc.state.phase == SessionPhase.levelUp) {
      return;
    }

    sessionBloc.add(const GameResumed());
    resumeEngine();
  }

  GameSnapshot buildSnapshot() {
    return GameSnapshot(
      score: _score,
      elapsedSeconds: _elapsedSeconds,
      defeatedEnemies: _defeatedEnemies,
      level: _level,
      experience: _experience,
      experienceToNextLevel: _experienceToNextLevel,
      playerHealth: player.currentHealth,
      maxHealth: player.maxHealth,
      skillCooldownSeconds: _skillCooldown.ceil(),
      activeSkillId: _activeSkillId,
      playerX: player.position.x,
      playerY: player.position.y,
      upgradeLevels: Map<String, int>.from(_upgradeLevels),
      pendingChoices: List<UpgradeChoice>.from(_pendingUpgradeChoices),
      isLevelUpPending: sessionBloc.state.phase == SessionPhase.levelUp,
      enemies: activeEnemies
          .map(
            (enemy) => EnemySnapshot(
              x: enemy.position.x,
              y: enemy.position.y,
              moveSpeed: enemy.moveSpeed,
              hitPoints: enemy.hitPoints,
              isElite: enemy.isElite,
            ),
          )
          .toList(),
      pickups: activePickups
          .map(
            (pickup) => PickupSnapshot(
              x: pickup.position.x,
              y: pickup.position.y,
              type: pickup.type == PickupType.medkit
                  ? 'medkit'
                  : 'experienceCrystal',
              amount: pickup.amount,
            ),
          )
          .toList(),
      savedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
  }

  void _publishSnapshot() {
    if (_isGameOver || !_isLoaded || onSnapshotChanged == null) {
      return;
    }
    onSnapshotChanged!(buildSnapshot());
  }

  void gainExperience(int amount) {
    if (_isGameOver) {
      return;
    }

    _experience += amount;
    while (_experience >= _experienceToNextLevel) {
      _experience -= _experienceToNextLevel;
      _level += 1;
      _experienceToNextLevel = _nextExperienceThreshold(_level);
      _publishExperienceState();
      _presentLevelUpChoices();
      return;
    }

    _publishExperienceState();
  }

  int _nextExperienceThreshold(int level) {
    return 40 + ((level - 1) * 18);
  }

  void _publishExperienceState() {
    sessionBloc.add(
      ExperienceProgressChanged(
        level: _level,
        experience: _experience,
        experienceToNextLevel: _experienceToNextLevel,
      ),
    );
  }

  void _presentLevelUpChoices() {
    pauseEngine();
    _pendingUpgradeChoices = UpgradeCatalog.randomChoices(
      random: _random,
      currentLevels: _upgradeLevels,
    );
    sessionBloc.add(LevelUpChoicesPresented(_pendingUpgradeChoices));
    _publishSnapshot();
  }

  void applyUpgrade(String upgradeId) {
    if (_isGameOver || sessionBloc.state.phase != SessionPhase.levelUp) {
      return;
    }

    _upgradeLevels.update(upgradeId, (value) => value + 1, ifAbsent: () => 1);
    if (upgradeId == 'phase_blink' || upgradeId == 'orbital_laser') {
      _activeSkillId = upgradeId;
      _skillCooldown = 0;
      _reportedSkillCooldown = 0;
      sessionBloc.add(const SkillCooldownChanged(0));
    }

    _recalculatePlayerStats();
    if (upgradeId == 'nano_repair') {
      player.currentHealth = math.min(
        player.maxHealth,
        player.currentHealth + 20,
      );
    }

    onPlayerHealthUpdated(player.currentHealth, player.maxHealth);
    _pendingUpgradeChoices = const <UpgradeChoice>[];
    sessionBloc.add(const LevelUpResolved());
    resumeEngine();
    _publishExperienceState();
    _publishSnapshot();
  }

  int _scaledDamage(int base) {
    return math.max(1, (base * _damageMultiplier).round());
  }

  double get _effectiveFireRateMultiplier {
    var result = 1.0 + _fireRateBonus;
    if (_comboFrenzyStacks > 0) {
      result += _comboFrenzyStacks * 0.01;
    }
    if (_phaseFrenzyTimer > 0) {
      result += 0.5;
    }
    return result;
  }

  void _recalculatePlayerStats() {
    final pulseLevel = _upgradeLevels['pulse_gun'] ?? 0;
    final knifeLevel = _upgradeLevels['quantum_knives'] ?? 0;
    final gravityLevel = _upgradeLevels['gravity_cannon'] ?? 0;
    final orbLevel = _upgradeLevels['orbital_spheres'] ?? 0;
    final flameLevel = _upgradeLevels['flame_aura'] ?? 0;
    final coreEnergyLevel = _upgradeLevels['core_energy'] ?? 0;
    final nanoRepairLevel = _upgradeLevels['nano_repair'] ?? 0;
    final magneticLevel = _upgradeLevels['magnetic_field'] ?? 0;
    final tacticalShieldLevel = _upgradeLevels['tactical_shield'] ?? 0;
    final greedLevel = _upgradeLevels['greed_contract'] ?? 0;
    final comboLevel = _upgradeLevels['combo_frenzy'] ?? 0;
    final voidEchoLevel = _upgradeLevels['void_echo'] ?? 0;
    final phaseBlinkLevel = _upgradeLevels['phase_blink'] ?? 0;
    final orbitalLaserLevel = _upgradeLevels['orbital_laser'] ?? 0;

    _pulseEmitterCount = switch (pulseLevel) {
      <= 1 => 1,
      2 || 3 => 2,
      _ => 3,
    };
    _pulsePierce = pulseLevel >= 3 ? 1 : 0;
    _pulseBaseDamage = pulseLevel >= 5 ? 10 : 4 + math.max(0, pulseLevel - 1);
    _pulseRadius = pulseLevel >= 5 ? 7 : 5;
    _pulseColor = pulseLevel >= 5
        ? const Color(0xFFFFC857)
        : const Color(0xFF69D2E7);

    _knifeCount = knifeLevel > 0 ? 3 : 0;
    _knifeBaseDamage = knifeLevel >= 2 ? 6 : 4;
    _knifeBounceCount = knifeLevel >= 3 ? 1 : 0;
    _knifeRadius = knifeLevel >= 2 ? 14 : 10;
    _knifeInterval = knifeLevel >= 4 ? 1.54 : 2.2;
    _knifeReturns = knifeLevel >= 5;

    _gravityBaseDamage = gravityLevel > 0 ? 3 : 0;
    _gravityRadius = gravityLevel >= 2 ? 72 : 60;
    _gravityExplosionDamage = gravityLevel >= 3 ? 12 : 0;
    _gravityCooldown = gravityLevel >= 4 ? 4.8 : 6;
    _gravityDuration = gravityLevel >= 5 ? 4 : 3;
    _gravityPullStrength = gravityLevel >= 5 ? 90 : 48;

    _orbCount = switch (orbLevel) {
      <= 0 => 0,
      1 => 3,
      _ => 4,
    };
    _orbDamage = orbLevel > 0 ? 2 : 0;
    _orbElectricDamage = orbLevel >= 3 ? 1 : 0;
    _orbRadius = orbLevel >= 4 ? 100 : 74;
    _orbShieldEnabled = orbLevel >= 5;

    _flameDamage = switch (flameLevel) {
      <= 0 => 0,
      5 => 4,
      _ => 2,
    };
    _flameRadius = flameLevel >= 2 ? 92 : 72;
    _flameSlowFactor = flameLevel >= 3 ? 0.85 : 1;
    _flameEnableBursts = flameLevel >= 4;
    _flameExecuteThreshold = flameLevel >= 5 ? 1.5 : 0;

    _damageMultiplier = 1.0;
    _fireRateBonus = 0;
    _damageReduction = 0;
    _regenerationPerSecond = 0;
    _experienceGainMultiplier = magneticLevel >= 1 ? 1.25 : 1;
    _pickupAttractRadius = magneticLevel >= 1 ? 128 : 96;
    _medkitDropChance = magneticLevel >= 3 ? 0.10 : 0;
    _reviveAvailable = nanoRepairLevel >= 3;
    _voidEchoEnabled = voidEchoLevel >= 1;
    _greedContractEnabled = greedLevel >= 1;
    _comboFrenzyEnabled = comboLevel >= 1;
    _tacticalShieldEnabled = tacticalShieldLevel >= 3;

    if (coreEnergyLevel >= 1) {
      _damageMultiplier += 0.10;
    }
    if (coreEnergyLevel >= 2) {
      _damageMultiplier += 0.10;
    }
    if (coreEnergyLevel >= 3) {
      _damageMultiplier += 0.15;
      _fireRateBonus += 0.05;
    }
    if (_greedContractEnabled) {
      _damageMultiplier += 0.40;
      _fireRateBonus += 0.20;
    }

    if (tacticalShieldLevel >= 1) {
      _damageReduction = 0.05;
    }
    if (tacticalShieldLevel >= 2) {
      _damageReduction = 0.10;
    }

    if (magneticLevel >= 2) {
      player.moveSpeed = 242;
    } else {
      player.moveSpeed = 220;
    }

    final maxHealth =
        100 +
        (nanoRepairLevel >= 1 ? 20 : 0) +
        (_greedContractEnabled ? -30 : 0);
    player.maxHealth = math.max(40, maxHealth);
    if (nanoRepairLevel >= 2) {
      _regenerationPerSecond = 0.6;
    }

    _playerAttackInterval = 0.45;
    _activeSkillCooldown = _activeSkillId == 'phase_blink' ? 5 : 8;
    if (_activeSkillId == null) {
      if (orbitalLaserLevel > 0) {
        _activeSkillId = 'orbital_laser';
      } else if (phaseBlinkLevel > 0) {
        _activeSkillId = 'phase_blink';
      }
    }

    _syncOrbitalSpheres();
    _syncFlameAura();
    player.currentHealth = math.min(player.currentHealth, player.maxHealth);
  }

  void _syncOrbitalSpheres() {
    for (final sphere in _orbitalSpheres) {
      sphere.removeFromParent();
    }
    _orbitalSpheres.clear();

    if (_orbCount <= 0) {
      return;
    }

    for (int i = 0; i < _orbCount; i++) {
      final sphere = OrbitalSphereComponent(
        index: i,
        totalCount: _orbCount,
        orbitRadius: _orbRadius,
        angularSpeed: 1.9,
        damage: _orbDamage,
        electricDamage: _orbElectricDamage,
      );
      _orbitalSpheres.add(sphere);
      add(sphere);
    }
  }

  void _syncFlameAura() {
    _flameAura?.removeFromParent();
    _flameAura = null;

    if (_flameDamage <= 0) {
      return;
    }

    _flameAura = FlameAuraComponent(
      radius: _flameRadius,
      damagePerTick: _scaledDamage(_flameDamage),
      slowFactor: _flameSlowFactor,
      enableBursts: _flameEnableBursts,
      executeThreshold: _flameExecuteThreshold,
    );
    add(_flameAura!);
  }
}
