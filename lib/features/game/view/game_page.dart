import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/widgets/sci_fi_ui.dart';
import '../../../core/storage/app_local_storage.dart';
import '../../../game/star_core_game.dart';
import '../../../game/models/game_snapshot.dart';
import '../../settings/cubit/settings_cubit.dart';
import '../../settings/model/desktop_settings.dart';
import '../../settings/view/settings_dialog.dart';
import '../bloc/game_session_bloc.dart';
import '../model/upgrade_choice.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key, this.initialSnapshot});

  final GameSnapshot? initialSnapshot;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with WidgetsBindingObserver {
  late final GameSessionBloc _sessionBloc;
  late final StarCoreGame _game;
  late final AppLocalStorage _storage;
  late final FocusNode _focusNode;
  late final StreamSubscription<DesktopSettings> _settingsSubscription;
  final Set<LogicalKeyboardKey> _pressedKeys = <LogicalKeyboardKey>{};

  bool get _supportsDesktopInput {
    if (kIsWeb) {
      return true;
    }

    return defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _sessionBloc = GameSessionBloc();
    _focusNode = FocusNode();
    _storage = context.read<AppLocalStorage>();
    _game = StarCoreGame(
      sessionBloc: _sessionBloc,
      showTouchControls: !_supportsDesktopInput,
      initialSnapshot: widget.initialSnapshot,
      onSnapshotChanged: _persistSnapshot,
      onSessionFinished: _clearResumeSnapshot,
    );
    _settingsSubscription = context.read<SettingsCubit>().stream.listen((
      settings,
    ) {
      _syncKeyboardMovement(settings);
    });
    _syncKeyboardMovement(context.read<SettingsCubit>().state);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestInputFocus();
    });
    Future<void>.delayed(const Duration(milliseconds: 150), _requestInputFocus);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (_sessionBloc.state.phase != SessionPhase.gameOver) {
        _pauseGame();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_sessionBloc.state.phase != SessionPhase.gameOver) {
      _persistSnapshot(_game.buildSnapshot());
    }
    _settingsSubscription.cancel();
    _focusNode.dispose();
    _sessionBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;

    return BlocProvider.value(
      value: _sessionBloc,
      child: BlocListener<SettingsCubit, DesktopSettings>(
        listener: (context, updatedSettings) {
          _syncKeyboardMovement(updatedSettings);
        },
        child: PopScope(
          canPop: _sessionBloc.state.phase == SessionPhase.gameOver,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _sessionBloc.state.phase != SessionPhase.gameOver) {
              _pauseGame();
            }
          },
          child: Focus(
            autofocus: true,
            focusNode: _focusNode,
            onKeyEvent: (_, event) => _onKeyEvent(event, settings),
            child: Scaffold(
              body: BlocBuilder<GameSessionBloc, GameSessionState>(
                builder: (context, state) {
                  return Stack(
                    children: [
                      Listener(
                        onPointerDown:
                            _supportsDesktopInput &&
                                state.phase == SessionPhase.running
                            ? (event) => _onPointerDown(event)
                            : null,
                        child: GameWidget(game: _game),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              _TopHud(state: state, onPausePressed: _pauseGame),
                              const Spacer(),
                              if (state.phase == SessionPhase.running ||
                                  state.phase == SessionPhase.paused)
                                _ExperienceHud(state: state),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: _supportsDesktopInput
                                    ? _DesktopHint(
                                        remainingSeconds:
                                            state.skillCooldownSeconds,
                                      )
                                    : _SkillButton(
                                        remainingSeconds:
                                            state.skillCooldownSeconds,
                                        onPressed: _game.activateNovaSkill,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (state.phase == SessionPhase.paused)
                        _PausePanel(
                          onResume: _resumeGame,
                          onSettings: _openSettings,
                          onBackToMenu: _backToMenu,
                        ),
                      if (state.phase == SessionPhase.levelUp)
                        _LevelUpPanel(
                          level: state.level,
                          choices: state.pendingChoices,
                          onSelected: _game.applyUpgrade,
                        ),
                      if (state.phase == SessionPhase.gameOver)
                        _GameOverPanel(
                          state: state,
                          onBackToMenu: () async {
                            await _clearResumeSnapshot();
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _persistSnapshot(GameSnapshot snapshot) async {
    await _storage.saveResumeSnapshot(snapshot);
  }

  Future<void> _clearResumeSnapshot() async {
    await _storage.clearResumeSnapshot();
  }

  void _pauseGame() {
    if (_sessionBloc.state.phase == SessionPhase.gameOver) {
      return;
    }

    _game.pauseSession();
    _persistSnapshot(_game.buildSnapshot());
  }

  void _resumeGame() {
    _game.resumeSession();
    _requestInputFocus();
  }

  Future<void> _openSettings() async {
    await showSettingsDialog(context);
    if (mounted) {
      _requestInputFocus();
    }
  }

  Future<void> _backToMenu() async {
    await _persistSnapshot(_game.buildSnapshot());
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  KeyEventResult _onKeyEvent(KeyEvent event, DesktopSettings settings) {
    if (!_supportsDesktopInput) {
      return KeyEventResult.ignored;
    }

    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      _pressedKeys.add(event.logicalKey);
      if (event.logicalKey == LogicalKeyboardKey.escape &&
          _sessionBloc.state.phase != SessionPhase.gameOver) {
        if (_sessionBloc.state.phase == SessionPhase.paused) {
          _resumeGame();
        } else {
          _pauseGame();
        }
      }
      _syncKeyboardMovement(settings);
      return KeyEventResult.handled;
    }

    if (event is KeyUpEvent) {
      _pressedKeys.remove(event.logicalKey);
      _syncKeyboardMovement(settings);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  void _requestInputFocus() {
    if (!mounted || !_supportsDesktopInput) {
      return;
    }
    if (!_focusNode.hasFocus) {
      _focusNode.requestFocus();
    }
  }

  void _syncKeyboardMovement(DesktopSettings settings) {
    if (!_supportsDesktopInput) {
      return;
    }

    final movement = Vector2.zero();
    if (_matches(settings.moveUpPrimaryKeyId, settings.moveUpSecondaryKeyId)) {
      movement.y -= 1;
    }
    if (_matches(
      settings.moveDownPrimaryKeyId,
      settings.moveDownSecondaryKeyId,
    )) {
      movement.y += 1;
    }
    if (_matches(
      settings.moveLeftPrimaryKeyId,
      settings.moveLeftSecondaryKeyId,
    )) {
      movement.x -= 1;
    }
    if (_matches(
      settings.moveRightPrimaryKeyId,
      settings.moveRightSecondaryKeyId,
    )) {
      movement.x += 1;
    }

    if (movement.length2 > 1) {
      movement.normalize();
    }
    _game.setKeyboardMovement(movement);
  }

  bool _matches(int primaryKeyId, int secondaryKeyId) {
    return _pressedKeys.any(
      (key) => key.keyId == primaryKeyId || key.keyId == secondaryKeyId,
    );
  }

  void _onPointerDown(PointerDownEvent event) {
    _requestInputFocus();
    if ((event.buttons & kPrimaryMouseButton) == 0) {
      return;
    }
    _game.activateNovaSkill();
  }
}

class _TopHud extends StatelessWidget {
  const _TopHud({required this.state, required this.onPausePressed});

  final GameSessionState state;
  final VoidCallback onPausePressed;

  @override
  Widget build(BuildContext context) {
    final timeText =
        '${(state.elapsedSeconds ~/ 60).toString().padLeft(2, '0')}:'
        '${(state.elapsedSeconds % 60).toString().padLeft(2, '0')}';

    return _GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: _HudValue(
              label: '生命',
              value: '${state.playerHealth}/${state.maxHealth}',
              icon: Icons.favorite_rounded,
            ),
          ),
          Expanded(
            child: _HudValue(
              label: '得分',
              value: '${state.score}',
              icon: Icons.auto_awesome_rounded,
            ),
          ),
          Expanded(
            child: _HudValue(
              label: '时间',
              value: timeText,
              icon: Icons.schedule_rounded,
            ),
          ),
          Expanded(
            child: _HudValue(
              label: '击杀',
              value: '${state.defeatedEnemies}',
              icon: Icons.gps_fixed_rounded,
            ),
          ),
          const SizedBox(width: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x1AFFFFFF),
              border: Border.all(color: const Color(0x22FFFFFF)),
            ),
            child: IconButton(
              onPressed: onPausePressed,
              icon: const Icon(Icons.pause_circle_filled),
              tooltip: '暂停',
            ),
          ),
        ],
      ),
    );
  }
}

class _HudValue extends StatelessWidget {
  const _HudValue({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF9FE9FF)),
        const SizedBox(height: 6),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: const Color(0xFF90A6BA)),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _ExperienceHud extends StatelessWidget {
  const _ExperienceHud({required this.state});

  final GameSessionState state;

  @override
  Widget build(BuildContext context) {
    final progress = state.experienceToNextLevel == 0
        ? 0.0
        : state.experience / state.experienceToNextLevel;

    return _GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, color: Color(0xFFFFC857)),
              const SizedBox(width: 8),
              Text(
                '等级 ${state.level}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress.clamp(0, 1)),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: animatedValue,
                  minHeight: 10,
                  backgroundColor: const Color(0x1FFFFFFF),
                  valueColor: const AlwaysStoppedAnimation(Color(0xFF69D2E7)),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            '经验 ${state.experience} / ${state.experienceToNextLevel}',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: const Color(0xFFB5C8D8)),
          ),
        ],
      ),
    );
  }
}

class _DesktopHint extends StatelessWidget {
  const _DesktopHint({required this.remainingSeconds});

  final int remainingSeconds;

  @override
  Widget build(BuildContext context) {
    return _GlassPanel(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text('WASD / 方向键移动'),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 220),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: remainingSeconds == 0
                  ? const Color(0xFFFFC857)
                  : const Color(0xFFB8C9D8),
              fontWeight: FontWeight.w700,
            ),
            child: Text(
              remainingSeconds == 0
                  ? '鼠标左键: 主动技能'
                  : '主动技能冷却中: ${remainingSeconds}s',
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelUpPanel extends StatelessWidget {
  const _LevelUpPanel({
    required this.level,
    required this.choices,
    required this.onSelected,
  });

  final int level;
  final List<UpgradeChoice> choices;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return _OverlayShell(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: _GlassPanel(
            padding: const EdgeInsets.all(24),
            borderRadius: 28,
            child: Padding(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: Icon(
                      Icons.upgrade_rounded,
                      size: 42,
                      color: Color(0xFFFFC857),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '升级了  Lv.$level',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '选择一个强化，游戏会继续。',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF9CB3C9),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: choices
                        .map(
                          (choice) => SizedBox(
                            width: 240,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.96, end: 1),
                              duration: const Duration(milliseconds: 260),
                              curve: Curves.easeOutBack,
                              builder: (context, value, child) {
                                return Transform.scale(
                                  scale: value,
                                  child: child,
                                );
                              },
                              child: OutlinedButton(
                                onPressed: () => onSelected(choice.id),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.all(16),
                                  backgroundColor: const Color(0x141A2F45),
                                  side: BorderSide(
                                    color: _rarityColor(choice.rarity),
                                    width: 1.4,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _rarityColor(
                                          choice.rarity,
                                        ).withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        '${_categoryLabel(choice.category)}  Lv.${choice.nextLevel}',
                                        style: TextStyle(
                                          color: _rarityColor(choice.rarity),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      choice.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: _rarityColor(choice.rarity),
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(choice.description),
                                    const SizedBox(height: 10),
                                    Text(
                                      choice.preview,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: const Color(0xFF9CB3C9),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _rarityColor(UpgradeRarity rarity) {
    return switch (rarity) {
      UpgradeRarity.common => const Color(0xFFE7EEF8),
      UpgradeRarity.rare => const Color(0xFF67B7FF),
      UpgradeRarity.epic => const Color(0xFFB37CFF),
      UpgradeRarity.legendary => const Color(0xFFFFC857),
    };
  }

  String _categoryLabel(UpgradeCategory category) {
    return switch (category) {
      UpgradeCategory.mainWeapon => '主武器',
      UpgradeCategory.subWeapon => '副武器',
      UpgradeCategory.activeSkill => '主动技',
      UpgradeCategory.passive => '被动',
      UpgradeCategory.special => '特殊',
    };
  }
}

class _SkillButton extends StatelessWidget {
  const _SkillButton({required this.remainingSeconds, required this.onPressed});

  final int remainingSeconds;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = remainingSeconds == 0;

    return FilledButton(
      onPressed: enabled ? onPressed : null,
      style: FilledButton.styleFrom(
        backgroundColor: enabled
            ? const Color(0xFFFFC857)
            : const Color(0xFF44515E),
        foregroundColor: const Color(0xFF08111F),
        shape: const CircleBorder(),
        fixedSize: const Size.square(84),
        elevation: enabled ? 12 : 0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bolt, size: 28),
          const SizedBox(height: 4),
          Text(enabled ? '脉冲' : '${remainingSeconds}s'),
        ],
      ),
    );
  }
}

class _PausePanel extends StatelessWidget {
  const _PausePanel({
    required this.onResume,
    required this.onSettings,
    required this.onBackToMenu,
  });

  final VoidCallback onResume;
  final VoidCallback onSettings;
  final VoidCallback onBackToMenu;

  @override
  Widget build(BuildContext context) {
    return _OverlayShell(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: _GlassPanel(
            borderRadius: 28,
            padding: const EdgeInsets.all(24),
            child: Padding(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.pause_circle_filled_rounded,
                    size: 48,
                    color: Color(0xFFFFC857),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '游戏已暂停',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: onResume, child: const Text('回到游戏')),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: onSettings,
                    child: const Text('设置'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: onBackToMenu,
                    child: const Text('回到主页面'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameOverPanel extends StatelessWidget {
  const _GameOverPanel({required this.state, required this.onBackToMenu});

  final GameSessionState state;
  final VoidCallback onBackToMenu;

  @override
  Widget build(BuildContext context) {
    final surviveSeconds = state.elapsedSeconds;
    return _OverlayShell(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: _GlassPanel(
            borderRadius: 28,
            padding: const EdgeInsets.all(24),
            child: Padding(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    size: 48,
                    color: Color(0xFFFF7B7B),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '任务失败',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  Text('最终得分：${state.score}'),
                  const SizedBox(height: 8),
                  Text('存活时间：${surviveSeconds}s'),
                  const SizedBox(height: 8),
                  Text('击败敌人：${state.defeatedEnemies}'),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: onBackToMenu,
                    child: const Text('返回主菜单'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.borderRadius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SciFiPanel(
      borderRadius: borderRadius,
      padding: padding,
      child: child,
    );
  }
}

class _OverlayShell extends StatelessWidget {
  const _OverlayShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      builder: (context, value, _) {
        return ColoredBox(
          color: const Color(0xAA03070E),
          child: Center(
            child: Transform.scale(
              scale: value,
              child: Opacity(opacity: value.clamp(0, 1), child: child),
            ),
          ),
        );
      },
    );
  }
}
