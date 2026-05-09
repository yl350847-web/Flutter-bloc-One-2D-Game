import '../../features/game/model/upgrade_choice.dart';

class GameSnapshot {
  const GameSnapshot({
    required this.score,
    required this.elapsedSeconds,
    required this.defeatedEnemies,
    required this.level,
    required this.experience,
    required this.experienceToNextLevel,
    required this.playerHealth,
    required this.maxHealth,
    required this.skillCooldownSeconds,
    required this.activeSkillId,
    required this.playerX,
    required this.playerY,
    required this.upgradeLevels,
    required this.pendingChoices,
    required this.isLevelUpPending,
    required this.enemies,
    required this.pickups,
    required this.savedAtEpochMs,
  });

  final int score;
  final int elapsedSeconds;
  final int defeatedEnemies;
  final int level;
  final int experience;
  final int experienceToNextLevel;
  final int playerHealth;
  final int maxHealth;
  final int skillCooldownSeconds;
  final String? activeSkillId;
  final double playerX;
  final double playerY;
  final Map<String, int> upgradeLevels;
  final List<UpgradeChoice> pendingChoices;
  final bool isLevelUpPending;
  final List<EnemySnapshot> enemies;
  final List<PickupSnapshot> pickups;
  final int savedAtEpochMs;

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'elapsedSeconds': elapsedSeconds,
      'defeatedEnemies': defeatedEnemies,
      'level': level,
      'experience': experience,
      'experienceToNextLevel': experienceToNextLevel,
      'playerHealth': playerHealth,
      'maxHealth': maxHealth,
      'skillCooldownSeconds': skillCooldownSeconds,
      'activeSkillId': activeSkillId,
      'playerX': playerX,
      'playerY': playerY,
      'upgradeLevels': upgradeLevels,
      'pendingChoices': pendingChoices
          .map((choice) => choice.toJson())
          .toList(),
      'isLevelUpPending': isLevelUpPending,
      'savedAtEpochMs': savedAtEpochMs,
      'enemies': enemies.map((enemy) => enemy.toJson()).toList(),
      'pickups': pickups.map((pickup) => pickup.toJson()).toList(),
    };
  }

  factory GameSnapshot.fromJson(Map<String, dynamic> json) {
    final enemiesJson = json['enemies'] as List<dynamic>? ?? const [];
    final pickupsJson = json['pickups'] as List<dynamic>? ?? const [];
    final pendingChoicesJson =
        json['pendingChoices'] as List<dynamic>? ?? const [];
    final levelsJson =
        json['upgradeLevels'] as Map<String, dynamic>? ?? const {};

    return GameSnapshot(
      score: json['score'] as int? ?? 0,
      elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
      defeatedEnemies: json['defeatedEnemies'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      experience: json['experience'] as int? ?? 0,
      experienceToNextLevel: json['experienceToNextLevel'] as int? ?? 40,
      playerHealth: json['playerHealth'] as int? ?? 100,
      maxHealth: json['maxHealth'] as int? ?? 100,
      skillCooldownSeconds: json['skillCooldownSeconds'] as int? ?? 0,
      activeSkillId: json['activeSkillId'] as String?,
      playerX: (json['playerX'] as num?)?.toDouble() ?? 0,
      playerY: (json['playerY'] as num?)?.toDouble() ?? 0,
      upgradeLevels: levelsJson.map(
        (key, value) => MapEntry(key, (value as num).toInt()),
      ),
      pendingChoices: pendingChoicesJson
          .map((item) => UpgradeChoice.fromJson(item as Map<String, dynamic>))
          .toList(),
      isLevelUpPending: json['isLevelUpPending'] as bool? ?? false,
      savedAtEpochMs: json['savedAtEpochMs'] as int? ?? 0,
      enemies: enemiesJson
          .map((item) => EnemySnapshot.fromJson(item as Map<String, dynamic>))
          .toList(),
      pickups: pickupsJson
          .map((item) => PickupSnapshot.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}

class EnemySnapshot {
  const EnemySnapshot({
    required this.x,
    required this.y,
    required this.moveSpeed,
    required this.hitPoints,
    required this.isElite,
  });

  final double x;
  final double y;
  final double moveSpeed;
  final int hitPoints;
  final bool isElite;

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'moveSpeed': moveSpeed,
      'hitPoints': hitPoints,
      'isElite': isElite,
    };
  }

  factory EnemySnapshot.fromJson(Map<String, dynamic> json) {
    return EnemySnapshot(
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      moveSpeed: (json['moveSpeed'] as num?)?.toDouble() ?? 100,
      hitPoints: json['hitPoints'] as int? ?? 1,
      isElite: json['isElite'] as bool? ?? false,
    );
  }
}

class PickupSnapshot {
  const PickupSnapshot({
    required this.x,
    required this.y,
    required this.type,
    required this.amount,
  });

  final double x;
  final double y;
  final String type;
  final int amount;

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'type': type,
      'amount': amount,
    };
  }

  factory PickupSnapshot.fromJson(Map<String, dynamic> json) {
    return PickupSnapshot(
      x: (json['x'] as num?)?.toDouble() ?? 0,
      y: (json['y'] as num?)?.toDouble() ?? 0,
      type: json['type'] as String? ?? 'experienceCrystal',
      amount: json['amount'] as int? ?? 1,
    );
  }
}
