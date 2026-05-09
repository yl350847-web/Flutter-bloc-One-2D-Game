import 'dart:math' as math;

import '../model/upgrade_choice.dart';

class UpgradeLevelDefinition {
  const UpgradeLevelDefinition({
    required this.level,
    required this.title,
    required this.description,
    required this.preview,
    required this.rarity,
  });

  final int level;
  final String title;
  final String description;
  final String preview;
  final UpgradeRarity rarity;
}

class UpgradeDefinition {
  const UpgradeDefinition({
    required this.id,
    required this.name,
    required this.category,
    required this.levels,
  });

  final String id;
  final String name;
  final UpgradeCategory category;
  final List<UpgradeLevelDefinition> levels;

  int get maxLevel => levels.length;

  UpgradeLevelDefinition? levelInfo(int level) {
    if (level < 1 || level > levels.length) {
      return null;
    }
    return levels[level - 1];
  }
}

class UpgradeCatalog {
  static const List<UpgradeDefinition> definitions = [
    UpgradeDefinition(
      id: 'pulse_gun',
      name: '高频脉冲枪',
      category: UpgradeCategory.mainWeapon,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '高频脉冲枪',
          description: '向最近的敌人发射单一能量脉冲。',
          preview: '解锁主武器，单发中等伤害。',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '双联脉冲枪',
          description: '增加 1 个脉冲发射器。',
          preview: '发射器数量 1 -> 2',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '穿透脉冲',
          description: '脉冲可穿透 1 个敌人。',
          preview: '脉冲获得穿透效果',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 4,
          title: '三联脉冲枪',
          description: '再增加 1 个脉冲发射器。',
          preview: '发射器数量 2 -> 3',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 5,
          title: '等离子束',
          description: '伤害大幅提升，并视为必定暴击。',
          preview: '伤害大幅提升，脉冲进化',
          rarity: UpgradeRarity.legendary,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'quantum_knives',
      name: '量子飞刀',
      category: UpgradeCategory.mainWeapon,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '量子飞刀',
          description: '每次攻击投掷 3 把飞刀。',
          preview: '解锁随机投掷飞刀',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '重型飞刀',
          description: '飞刀尺寸变大，伤害范围增加。',
          preview: '尺寸与命中范围提升',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '弹射刀阵',
          description: '击中后可弹射到附近另一个敌人。',
          preview: '新增 1 次弹射',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 4,
          title: '高速旋刃',
          description: '攻击频率提升 30%。',
          preview: '飞刀攻击频率 +30%',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 5,
          title: '回旋刃',
          description: '飞刀飞出后会回到玩家身边造成二次伤害。',
          preview: '获得回旋二段伤害',
          rarity: UpgradeRarity.legendary,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'gravity_cannon',
      name: '引力黑洞炮',
      category: UpgradeCategory.mainWeapon,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '引力黑洞炮',
          description: '发射持续 3 秒的小型黑洞。',
          preview: '解锁持续伤害黑洞',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '扩张引力井',
          description: '黑洞吸附范围扩大 20%。',
          preview: '范围提升 20%',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '终结坍缩',
          description: '黑洞结束时造成额外爆炸伤害。',
          preview: '增加终结爆炸',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 4,
          title: '快速重构',
          description: '冷却时间减少 20%。',
          preview: '冷却减少 20%',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 5,
          title: '奇点发生器',
          description: '吸附力极强，能更长时间限制高威胁目标。',
          preview: '引力与伤害显著提升',
          rarity: UpgradeRarity.legendary,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'orbital_spheres',
      name: '浮游机械球',
      category: UpgradeCategory.subWeapon,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '浮游机械球',
          description: '生成 3 个机械球围绕玩家旋转。',
          preview: '解锁环绕防御球',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '增殖模块',
          description: '机械球数量 +1。',
          preview: '机械球数量增加',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '带电矩阵',
          description: '接触敌人时附带持续电弧伤害。',
          preview: '增加持续电弧伤害',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 4,
          title: '广域轨道',
          description: '旋转半径扩大，覆盖范围更广。',
          preview: '轨道半径扩大',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 5,
          title: '防御立场',
          description: '受伤时可消耗一枚机械球抵消一次伤害。',
          preview: '获得应急防御效果',
          rarity: UpgradeRarity.legendary,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'flame_aura',
      name: '烈焰光环',
      category: UpgradeCategory.subWeapon,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '烈焰光环',
          description: '持续灼烧周围近距离敌人。',
          preview: '解锁近距离持续伤害',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '扩散火环',
          description: '火焰范围扩大。',
          preview: '火焰范围提升',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '灼烧迟滞',
          description: '被燃烧的敌人移动速度降低 15%。',
          preview: '附带减速效果',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 4,
          title: '爆燃气泡',
          description: '火环中会周期性产生范围爆炸。',
          preview: '新增随机爆炸',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 5,
          title: '地狱火',
          description: '伤害翻倍，并可斩杀低血量敌人。',
          preview: '伤害与斩杀能力大幅提升',
          rarity: UpgradeRarity.legendary,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'phase_blink',
      name: '相位闪现',
      category: UpgradeCategory.activeSkill,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '相位闪现',
          description: '向当前移动方向闪现一段距离，冷却 5 秒。',
          preview: '左键技能改为位移闪现',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '残影爆裂',
          description: '闪现结束后残影爆炸造成范围伤害。',
          preview: '新增闪现爆炸',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '极速跃迁',
          description: '冷却缩短至 3.5 秒。',
          preview: '闪现冷却减少',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 4,
          title: '干扰路径',
          description: '路径上的敌人会被短暂眩晕。',
          preview: '路径附带控制效果',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 5,
          title: '战斗相位',
          description: '闪现后短时间内攻击速度提升 50%。',
          preview: '闪现后获得攻速爆发',
          rarity: UpgradeRarity.legendary,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'orbital_laser',
      name: '轨道激光打击',
      category: UpgradeCategory.activeSkill,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '轨道激光打击',
          description: '对随机区域进行 3 次激光打击。',
          preview: '左键技能改为激光轰炸',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '扩编打击群',
          description: '打击次数 +2。',
          preview: '打击次数提升到 5',
          rarity: UpgradeRarity.rare,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '宽域光束',
          description: '激光束变宽，伤害范围更大。',
          preview: '范围扩大',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 4,
          title: '目标优先',
          description: '优先锁定高威胁单位所在区域。',
          preview: '更稳定地命中敌群',
          rarity: UpgradeRarity.epic,
        ),
        UpgradeLevelDefinition(
          level: 5,
          title: '辐射区',
          description: '打击结束后留下持续伤害区域。',
          preview: '新增残留伤害区域',
          rarity: UpgradeRarity.legendary,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'core_energy',
      name: '核心能源',
      category: UpgradeCategory.passive,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '核心能源 I',
          description: '所有武器伤害 +10%。',
          preview: '全局伤害 +10%',
          rarity: UpgradeRarity.common,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '核心能源 II',
          description: '所有武器伤害再提升 +10%。',
          preview: '全局伤害再次 +10%',
          rarity: UpgradeRarity.common,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '核心能源 III',
          description: '所有武器伤害 +15%，攻击频率 +5%。',
          preview: '全局伤害 +15%，攻速 +5%',
          rarity: UpgradeRarity.rare,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'nano_repair',
      name: '纳米修复液',
      category: UpgradeCategory.passive,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '纳米修复液 I',
          description: '最大生命值 +20。',
          preview: '生命上限 +20',
          rarity: UpgradeRarity.common,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '纳米修复液 II',
          description: '生命恢复速度提升。',
          preview: '每秒恢复少量生命',
          rarity: UpgradeRarity.common,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '纳米修复液 III',
          description: '致命伤害时保留 1 点生命值并短暂无敌。',
          preview: '获得一次保命效果',
          rarity: UpgradeRarity.epic,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'magnetic_field',
      name: '磁力引力场',
      category: UpgradeCategory.passive,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '磁力引力场 I',
          description: '经验晶体吸取范围提升 30%。',
          preview: '资源吸取半径提升',
          rarity: UpgradeRarity.common,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '磁力引力场 II',
          description: '移动速度 +10%。',
          preview: '移速 +10%',
          rarity: UpgradeRarity.common,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '磁力引力场 III',
          description: '击败敌人有概率掉落血包。',
          preview: '获得击杀掉落治疗效果',
          rarity: UpgradeRarity.rare,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'tactical_shield',
      name: '战术护盾',
      category: UpgradeCategory.passive,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '战术护盾 I',
          description: '受到伤害减少 5%。',
          preview: '伤害减免 5%',
          rarity: UpgradeRarity.common,
        ),
        UpgradeLevelDefinition(
          level: 2,
          title: '战术护盾 II',
          description: '受到伤害减少 10%。',
          preview: '伤害减免提高到 10%',
          rarity: UpgradeRarity.common,
        ),
        UpgradeLevelDefinition(
          level: 3,
          title: '战术护盾 III',
          description: '连续击杀后获得短时全免伤护盾。',
          preview: '新增阶段性护盾',
          rarity: UpgradeRarity.rare,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'void_echo',
      name: '虚空回响',
      category: UpgradeCategory.special,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '虚空回响',
          description: '攻击时有概率触发短暂分身模仿攻击。',
          preview: '攻击有概率复制一次',
          rarity: UpgradeRarity.epic,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'greed_contract',
      name: '贪婪契约',
      category: UpgradeCategory.special,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '贪婪契约',
          description: '最大生命值下降，但所有武器伤害与频率提升。',
          preview: '牺牲生存，换取爆发输出',
          rarity: UpgradeRarity.epic,
        ),
      ],
    ),
    UpgradeDefinition(
      id: 'combo_frenzy',
      name: '连击狂热',
      category: UpgradeCategory.special,
      levels: [
        UpgradeLevelDefinition(
          level: 1,
          title: '连击狂热',
          description: '每击败一个敌人，短时间内攻击速度叠加提升。',
          preview: '通过连续击杀叠加攻速',
          rarity: UpgradeRarity.epic,
        ),
      ],
    ),
  ];

  static UpgradeDefinition byId(String id) {
    return definitions.firstWhere((item) => item.id == id);
  }

  static List<UpgradeChoice> randomChoices({
    required math.Random random,
    required Map<String, int> currentLevels,
  }) {
    final available = definitions.where((definition) {
      final level = currentLevels[definition.id] ?? 0;
      return level < definition.maxLevel;
    }).toList();

    available.shuffle(random);

    final selected = <UpgradeChoice>[];
    final usedCategories = <UpgradeCategory>{};

    for (final definition in available) {
      final currentLevel = currentLevels[definition.id] ?? 0;
      final nextLevel = currentLevel + 1;
      final levelInfo = definition.levelInfo(nextLevel);
      if (levelInfo == null) {
        continue;
      }

      if (selected.length < 2 && usedCategories.contains(definition.category)) {
        continue;
      }

      selected.add(
        UpgradeChoice(
          id: definition.id,
          title: levelInfo.title,
          description: levelInfo.description,
          category: definition.category,
          rarity: levelInfo.rarity,
          currentLevel: currentLevel,
          nextLevel: nextLevel,
          preview: levelInfo.preview,
        ),
      );
      usedCategories.add(definition.category);

      if (selected.length == 3) {
        return selected;
      }
    }

    for (final definition in available) {
      if (selected.length == 3 ||
          selected.any((choice) => choice.id == definition.id)) {
        continue;
      }

      final currentLevel = currentLevels[definition.id] ?? 0;
      final nextLevel = currentLevel + 1;
      final levelInfo = definition.levelInfo(nextLevel);
      if (levelInfo == null) {
        continue;
      }

      selected.add(
        UpgradeChoice(
          id: definition.id,
          title: levelInfo.title,
          description: levelInfo.description,
          category: definition.category,
          rarity: levelInfo.rarity,
          currentLevel: currentLevel,
          nextLevel: nextLevel,
          preview: levelInfo.preview,
        ),
      );
    }

    return selected.take(3).toList();
  }
}
