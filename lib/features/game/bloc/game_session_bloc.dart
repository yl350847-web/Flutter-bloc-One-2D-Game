import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../model/upgrade_choice.dart';

part 'game_session_event.dart';
part 'game_session_state.dart';

class GameSessionBloc extends Bloc<GameSessionEvent, GameSessionState> {
  GameSessionBloc() : super(const GameSessionState()) {
    on<GameSessionStarted>(_onStarted);
    on<GameScoreChanged>(_onScoreChanged);
    on<PlayerHealthChanged>(_onHealthChanged);
    on<GameElapsedChanged>(_onElapsedChanged);
    on<SkillCooldownChanged>(_onSkillCooldownChanged);
    on<ExperienceProgressChanged>(_onExperienceChanged);
    on<LevelUpChoicesPresented>(_onLevelUpChoicesPresented);
    on<LevelUpResolved>(_onLevelUpResolved);
    on<GamePaused>(_onPaused);
    on<GameResumed>(_onResumed);
    on<GameOverTriggered>(_onGameOverTriggered);
  }

  void _onStarted(GameSessionStarted event, Emitter<GameSessionState> emit) {
    emit(
      state.copyWith(
        phase: SessionPhase.running,
        score: 0,
        elapsedSeconds: 0,
        playerHealth: event.maxHealth,
        maxHealth: event.maxHealth,
        defeatedEnemies: 0,
        skillCooldownSeconds: 0,
        level: 1,
        experience: 0,
        experienceToNextLevel: 40,
        pendingChoices: const <UpgradeChoice>[],
      ),
    );
  }

  void _onScoreChanged(GameScoreChanged event, Emitter<GameSessionState> emit) {
    emit(
      state.copyWith(
        score: event.score,
        defeatedEnemies: event.defeatedEnemies,
      ),
    );
  }

  void _onHealthChanged(
    PlayerHealthChanged event,
    Emitter<GameSessionState> emit,
  ) {
    emit(
      state.copyWith(
        playerHealth: event.currentHealth,
        maxHealth: event.maxHealth,
      ),
    );
  }

  void _onElapsedChanged(
    GameElapsedChanged event,
    Emitter<GameSessionState> emit,
  ) {
    emit(state.copyWith(elapsedSeconds: event.elapsedSeconds));
  }

  void _onSkillCooldownChanged(
    SkillCooldownChanged event,
    Emitter<GameSessionState> emit,
  ) {
    emit(state.copyWith(skillCooldownSeconds: event.remainingSeconds));
  }

  void _onExperienceChanged(
    ExperienceProgressChanged event,
    Emitter<GameSessionState> emit,
  ) {
    emit(
      state.copyWith(
        level: event.level,
        experience: event.experience,
        experienceToNextLevel: event.experienceToNextLevel,
      ),
    );
  }

  void _onLevelUpChoicesPresented(
    LevelUpChoicesPresented event,
    Emitter<GameSessionState> emit,
  ) {
    emit(
      state.copyWith(
        phase: SessionPhase.levelUp,
        pendingChoices: event.choices,
      ),
    );
  }

  void _onLevelUpResolved(
    LevelUpResolved event,
    Emitter<GameSessionState> emit,
  ) {
    if (state.phase == SessionPhase.gameOver) {
      return;
    }
    emit(
      state.copyWith(
        phase: SessionPhase.running,
        pendingChoices: const <UpgradeChoice>[],
      ),
    );
  }

  void _onPaused(GamePaused event, Emitter<GameSessionState> emit) {
    if (state.phase == SessionPhase.gameOver ||
        state.phase == SessionPhase.levelUp) {
      return;
    }
    emit(state.copyWith(phase: SessionPhase.paused));
  }

  void _onResumed(GameResumed event, Emitter<GameSessionState> emit) {
    if (state.phase == SessionPhase.gameOver ||
        state.phase == SessionPhase.levelUp) {
      return;
    }
    emit(state.copyWith(phase: SessionPhase.running));
  }

  void _onGameOverTriggered(
    GameOverTriggered event,
    Emitter<GameSessionState> emit,
  ) {
    emit(state.copyWith(phase: SessionPhase.gameOver));
  }
}
