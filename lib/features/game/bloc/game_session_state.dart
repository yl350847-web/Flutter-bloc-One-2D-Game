part of 'game_session_bloc.dart';

enum SessionPhase { idle, running, paused, levelUp, gameOver }

class GameSessionState extends Equatable {
  const GameSessionState({
    this.phase = SessionPhase.idle,
    this.score = 0,
    this.elapsedSeconds = 0,
    this.playerHealth = 100,
    this.maxHealth = 100,
    this.defeatedEnemies = 0,
    this.skillCooldownSeconds = 0,
    this.level = 1,
    this.experience = 0,
    this.experienceToNextLevel = 40,
    this.pendingChoices = const <UpgradeChoice>[],
  });

  final SessionPhase phase;
  final int score;
  final int elapsedSeconds;
  final int playerHealth;
  final int maxHealth;
  final int defeatedEnemies;
  final int skillCooldownSeconds;
  final int level;
  final int experience;
  final int experienceToNextLevel;
  final List<UpgradeChoice> pendingChoices;

  GameSessionState copyWith({
    SessionPhase? phase,
    int? score,
    int? elapsedSeconds,
    int? playerHealth,
    int? maxHealth,
    int? defeatedEnemies,
    int? skillCooldownSeconds,
    int? level,
    int? experience,
    int? experienceToNextLevel,
    List<UpgradeChoice>? pendingChoices,
  }) {
    return GameSessionState(
      phase: phase ?? this.phase,
      score: score ?? this.score,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      playerHealth: playerHealth ?? this.playerHealth,
      maxHealth: maxHealth ?? this.maxHealth,
      defeatedEnemies: defeatedEnemies ?? this.defeatedEnemies,
      skillCooldownSeconds: skillCooldownSeconds ?? this.skillCooldownSeconds,
      level: level ?? this.level,
      experience: experience ?? this.experience,
      experienceToNextLevel:
          experienceToNextLevel ?? this.experienceToNextLevel,
      pendingChoices: pendingChoices ?? this.pendingChoices,
    );
  }

  @override
  List<Object> get props => [
    phase,
    score,
    elapsedSeconds,
    playerHealth,
    maxHealth,
    defeatedEnemies,
    skillCooldownSeconds,
    level,
    experience,
    experienceToNextLevel,
    pendingChoices,
  ];
}
