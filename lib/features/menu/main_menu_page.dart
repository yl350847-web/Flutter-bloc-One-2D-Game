import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/widgets/animated_space_backdrop.dart';
import '../../app/widgets/sci_fi_ui.dart';
import '../../core/assets/game_assets.dart';
import '../../core/platform/app_exit.dart';
import '../../core/storage/app_local_storage.dart';
import '../../game/models/game_snapshot.dart';
import '../game/view/game_page.dart';
import '../settings/view/settings_dialog.dart';

class MainMenuPage extends StatefulWidget {
  const MainMenuPage({super.key});

  @override
  State<MainMenuPage> createState() => _MainMenuPageState();
}

class _MainMenuPageState extends State<MainMenuPage> {
  GameSnapshot? _resumeSnapshot;

  @override
  void initState() {
    super.initState();
    _loadResumeSnapshot();
  }

  Future<void> _loadResumeSnapshot() async {
    final snapshot = context.read<AppLocalStorage>().loadResumeSnapshot();
    if (!mounted) {
      return;
    }

    setState(() {
      _resumeSnapshot = snapshot;
    });
  }

  Future<void> _openGame({GameSnapshot? initialSnapshot}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GamePage(initialSnapshot: initialSnapshot),
      ),
    );
    if (mounted) {
      await _loadResumeSnapshot();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSpaceBackdrop(
        child: Stack(
          children: [
            Positioned(
              left: 40,
              top: 80,
              child: _GlowOrb(
                color: const Color(0x334ED9FF),
                size: 160,
              ),
            ),
            Positioned(
              right: -20,
              bottom: 80,
              child: _GlowOrb(
                color: const Color(0x22B37CFF),
                size: 240,
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxWidth < 760;
                      return compact
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _HeroSection(resumeSnapshot: _resumeSnapshot),
                                const SizedBox(height: 24),
                                _MenuPanel(
                                  resumeSnapshot: _resumeSnapshot,
                                  onStart: () => _openGame(),
                                  onResume: () =>
                                      _openGame(initialSnapshot: _resumeSnapshot),
                                  onSettings: () => showSettingsDialog(context),
                                  onExit: closeApp,
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: _HeroSection(
                                    resumeSnapshot: _resumeSnapshot,
                                  ),
                                ),
                                const SizedBox(width: 28),
                                Expanded(
                                  flex: 4,
                                  child: _MenuPanel(
                                    resumeSnapshot: _resumeSnapshot,
                                    onStart: () => _openGame(),
                                    onResume: () => _openGame(
                                      initialSnapshot: _resumeSnapshot,
                                    ),
                                    onSettings: () => showSettingsDialog(context),
                                    onExit: closeApp,
                                  ),
                                ),
                              ],
                            );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.resumeSnapshot});

  final GameSnapshot? resumeSnapshot;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 24 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0x1A69D2E7),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: const Color(0x4069D2E7)),
            ),
            child: const Text(
              'FLUTTER + FLAME 生存动作原型',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: Color(0xFFA9E9F3),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                colors: [Color(0xFFEFFAFF), Color(0xFF8BE9FF)],
              ).createShader(bounds);
            },
            child: Text(
              '星核守护者',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                height: 0.95,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '构筑主武器、副武器、主动技能与被动强化，在不断压近的敌潮中活到最后。',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFFC4D8E8),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _InfoChip(icon: Icons.gamepad, text: '键盘移动 / 鼠标施法'),
              _InfoChip(icon: Icons.auto_awesome, text: '升级三选一构筑'),
              _InfoChip(icon: Icons.shield, text: '精英敌人与资源掉落'),
            ],
          ),
          const SizedBox(height: 26),
          const _AssetPreviewStrip(),
          if (resumeSnapshot != null) ...[
            const SizedBox(height: 26),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0x1AFFFFFF),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0x22FFFFFF)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.restore, color: Color(0xFFFFC857)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '检测到未结束游戏',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '等级 ${resumeSnapshot!.level}  ·  得分 ${resumeSnapshot!.score}  ·  击杀 ${resumeSnapshot!.defeatedEnemies}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF9CB3C9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MenuPanel extends StatelessWidget {
  const _MenuPanel({
    required this.resumeSnapshot,
    required this.onStart,
    required this.onResume,
    required this.onSettings,
    required this.onExit,
  });

  final GameSnapshot? resumeSnapshot;
  final VoidCallback onStart;
  final VoidCallback onResume;
  final VoidCallback onSettings;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(32 * (1 - value), 0),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: SciFiPanel(
        borderRadius: 28,
        padding: const EdgeInsets.all(24),
        child: Padding(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '指挥终端',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '进入战斗、调整设置或继续上一局。',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF9CB3C9),
                ),
              ),
              const SizedBox(height: 24),
              _MenuActionButton(
                icon: Icons.play_arrow_rounded,
                label: '开始游戏',
                highlighted: true,
                onPressed: onStart,
              ),
              const SizedBox(height: 14),
              if (resumeSnapshot != null) ...[
                _MenuActionButton(
                  icon: Icons.restore_rounded,
                  label: '回到上把游戏',
                  onPressed: onResume,
                ),
                const SizedBox(height: 14),
              ],
              _MenuActionButton(
                icon: Icons.tune_rounded,
                label: '设置',
                onPressed: onSettings,
              ),
              const SizedBox(height: 14),
              _MenuActionButton(
                icon: Icons.logout_rounded,
                label: '退出',
                onPressed: onExit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuActionButton extends StatelessWidget {
  const _MenuActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final background = highlighted
        ? const LinearGradient(
            colors: [Color(0xFF69D2E7), Color(0xFF3D8DFF)],
          )
        : const LinearGradient(
            colors: [Color(0x221B3042), Color(0x221B3042)],
          );
    return SciFiButtonFrame(
      highlighted: highlighted,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: highlighted
                ? const Color(0x5528B8D7)
                : const Color(0x332B5A7A),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: highlighted ? const Color(0xFF061018) : Colors.white,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: highlighted
                            ? const Color(0xFF061018)
                            : const Color(0xFFF1FAFF),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: highlighted
                        ? const Color(0xFF061018)
                        : Colors.white70,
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0x22FFFFFF)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: const Color(0xFF9FE9FF)),
            const SizedBox(width: 8),
            Text(text),
          ],
        ),
      ),
    );
  }
}

class _AssetPreviewStrip extends StatelessWidget {
  const _AssetPreviewStrip();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: const [
        _AssetPreviewCard(
          title: '玩家',
          assetPath: GameAssets.playerUnit,
          glow: Color(0x3369D2E7),
        ),
        _AssetPreviewCard(
          title: '敌人',
          assetPath: GameAssets.enemyUnitA,
          glow: Color(0x33FF8A65),
        ),
        _AssetPreviewCard(
          title: '精英',
          assetPath: GameAssets.eliteUnit,
          glow: Color(0x33B37CFF),
        ),
        _AssetPreviewCard(
          title: '准星',
          assetPath: GameAssets.crosshairBlue,
          glow: Color(0x334ED9FF),
        ),
      ],
    );
  }
}

class _AssetPreviewCard extends StatelessWidget {
  const _AssetPreviewCard({
    required this.title,
    required this.assetPath,
    required this.glow,
  });

  final String title;
  final String assetPath;
  final Color glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x1AFFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x22FFFFFF)),
        boxShadow: [
          BoxShadow(
            color: glow,
            blurRadius: 18,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 34,
            height: 34,
            child: Image.asset(
              assetPath,
              filterQuality: FilterQuality.none,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: const Color(0xFFB7CDDD),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.92, end: 1.08),
        duration: const Duration(seconds: 3),
        curve: Curves.easeInOut,
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        onEnd: () {},
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color,
                blurRadius: 48,
                spreadRadius: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
