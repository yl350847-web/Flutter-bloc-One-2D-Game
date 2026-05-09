import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xinghe/core/assets/game_assets.dart';
import 'package:xinghe/features/game/data/upgrade_catalog.dart';
import 'package:xinghe/features/game/model/upgrade_choice.dart';
import 'package:xinghe/game/models/game_snapshot.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('关键资源可加载', () {
    const assetPaths = <String>[
      GameAssets.playerUnit,
      GameAssets.enemyUnitA,
      GameAssets.enemyUnitB,
      GameAssets.eliteUnit,
      GameAssets.crosshairBlue,
      GameAssets.bgTilePrimary,
      GameAssets.bgTileSecondary,
      GameAssets.bgStructure,
      GameAssets.bgCrystal,
      GameAssets.panelGlass,
      GameAssets.buttonRectangle,
    ];

    for (final assetPath in assetPaths) {
      test('加载资源: $assetPath', () async {
        final data = await rootBundle.load(assetPath);
        expect(data.lengthInBytes, greaterThan(0));
      });
    }
  });

  group('升级目录逻辑', () {
    test('随机升级选项最多返回 3 个且不包含重复项', () {
      final choices = UpgradeCatalog.randomChoices(
        random: math.Random(42),
        currentLevels: const <String, int>{'pulse_gun': 1},
      );

      expect(choices, isNotEmpty);
      expect(choices.length, lessThanOrEqualTo(3));
      expect(
        choices.map((choice) => choice.id).toSet().length,
        equals(choices.length),
      );
    });

    test('满级内容不会继续进入随机池', () {
      final choices = UpgradeCatalog.randomChoices(
        random: math.Random(7),
        currentLevels: <String, int>{
          for (final definition in UpgradeCatalog.definitions)
            definition.id: definition.maxLevel,
        },
      );

      expect(choices, isEmpty);
    });
  });

  group('对局快照序列化', () {
    test('序列化后可以完整还原关键字段', () {
      const snapshot = GameSnapshot(
        score: 120,
        elapsedSeconds: 88,
        defeatedEnemies: 16,
        level: 4,
        experience: 12,
        experienceToNextLevel: 76,
        playerHealth: 66,
        maxHealth: 120,
        skillCooldownSeconds: 3,
        activeSkillId: 'phase_blink',
        playerX: 123.5,
        playerY: 456.5,
        upgradeLevels: {'pulse_gun': 2, 'core_energy': 1},
        pendingChoices: [
          UpgradeChoice(
            id: 'core_energy',
            title: '核心能源 I',
            description: '所有武器伤害 +10%。',
            category: UpgradeCategory.passive,
            rarity: UpgradeRarity.common,
            currentLevel: 0,
            nextLevel: 1,
            preview: '全局伤害 +10%',
          ),
        ],
        isLevelUpPending: true,
        enemies: [
          EnemySnapshot(
            x: 10,
            y: 20,
            moveSpeed: 120,
            hitPoints: 8,
            isElite: true,
          ),
        ],
        pickups: [
          PickupSnapshot(
            x: 30,
            y: 40,
            type: 'experienceCrystal',
            amount: 14,
          ),
        ],
        savedAtEpochMs: 123456789,
      );

      final restored = GameSnapshot.fromJson(snapshot.toJson());

      expect(restored.score, snapshot.score);
      expect(restored.activeSkillId, snapshot.activeSkillId);
      expect(restored.upgradeLevels, snapshot.upgradeLevels);
      expect(restored.pendingChoices.first.id, 'core_energy');
      expect(restored.enemies.first.isElite, isTrue);
      expect(restored.pickups.first.type, 'experienceCrystal');
    });
  });
}
