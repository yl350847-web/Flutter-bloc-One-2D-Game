import 'package:equatable/equatable.dart';

enum UpgradeCategory { mainWeapon, subWeapon, activeSkill, passive, special }

enum UpgradeRarity { common, rare, epic, legendary }

class UpgradeChoice extends Equatable {
  const UpgradeChoice({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.rarity,
    required this.currentLevel,
    required this.nextLevel,
    required this.preview,
  });

  final String id;
  final String title;
  final String description;
  final UpgradeCategory category;
  final UpgradeRarity rarity;
  final int currentLevel;
  final int nextLevel;
  final String preview;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category.name,
      'rarity': rarity.name,
      'currentLevel': currentLevel,
      'nextLevel': nextLevel,
      'preview': preview,
    };
  }

  factory UpgradeChoice.fromJson(Map<String, dynamic> json) {
    return UpgradeChoice(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: UpgradeCategory.values.firstWhere(
        (item) => item.name == json['category'],
        orElse: () => UpgradeCategory.passive,
      ),
      rarity: UpgradeRarity.values.firstWhere(
        (item) => item.name == json['rarity'],
        orElse: () => UpgradeRarity.common,
      ),
      currentLevel: json['currentLevel'] as int? ?? 0,
      nextLevel: json['nextLevel'] as int? ?? 1,
      preview: json['preview'] as String? ?? '',
    );
  }

  @override
  List<Object> get props => [
    id,
    title,
    description,
    category,
    rarity,
    currentLevel,
    nextLevel,
    preview,
  ];
}
