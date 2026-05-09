part of 'game_session_bloc.dart';

sealed class GameSessionEvent extends Equatable {
  const GameSessionEvent();

  @override
  List<Object> get props => [];
}

final class GameSessionStarted extends GameSessionEvent {
  const GameSessionStarted({required this.maxHealth});

  final int maxHealth;

  @override
  List<Object> get props => [maxHealth];
}

final class GameScoreChanged extends GameSessionEvent {
  const GameScoreChanged({required this.score, required this.defeatedEnemies});

  final int score;
  final int defeatedEnemies;

  @override
  List<Object> get props => [score, defeatedEnemies];
}

final class PlayerHealthChanged extends GameSessionEvent {
  const PlayerHealthChanged({
    required this.currentHealth,
    required this.maxHealth,
  });

  final int currentHealth;
  final int maxHealth;

  @override
  List<Object> get props => [currentHealth, maxHealth];
}

final class GameElapsedChanged extends GameSessionEvent {
  const GameElapsedChanged(this.elapsedSeconds);

  final int elapsedSeconds;

  @override
  List<Object> get props => [elapsedSeconds];
}

final class SkillCooldownChanged extends GameSessionEvent {
  const SkillCooldownChanged(this.remainingSeconds);

  final int remainingSeconds;

  @override
  List<Object> get props => [remainingSeconds];
}

final class ExperienceProgressChanged extends GameSessionEvent {
  const ExperienceProgressChanged({
    required this.level,
    required this.experience,
    required this.experienceToNextLevel,
  });

  final int level;
  final int experience;
  final int experienceToNextLevel;

  @override
  List<Object> get props => [level, experience, experienceToNextLevel];
}

final class LevelUpChoicesPresented extends GameSessionEvent {
  const LevelUpChoicesPresented(this.choices);

  final List<UpgradeChoice> choices;

  @override
  List<Object> get props => [choices];
}

final class LevelUpResolved extends GameSessionEvent {
  const LevelUpResolved();
}

final class GamePaused extends GameSessionEvent {
  const GamePaused();
}

final class GameResumed extends GameSessionEvent {
  const GameResumed();
}

final class GameOverTriggered extends GameSessionEvent {
  const GameOverTriggered();
}
