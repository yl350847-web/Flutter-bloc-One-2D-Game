import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/settings_cubit.dart';
import '../model/desktop_settings.dart';

Future<void> showSettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _SettingsDialog(),
  );
}

class _SettingsDialog extends StatelessWidget {
  const _SettingsDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF142033),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: BlocBuilder<SettingsCubit, DesktopSettings>(
            builder: (context, settings) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '设置',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '电脑端移动支持两套按键，默认是 WASD 和方向键。左键释放大招。',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF9CB3C9),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '按键设置',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    _BindingRow(
                      title: '向上移动',
                      primaryLabel:
                          settings.labelOf(DesktopAction.moveUp, secondary: false),
                      secondaryLabel:
                          settings.labelOf(DesktopAction.moveUp, secondary: true),
                      onPrimaryPressed: () => _rebind(
                        context,
                        DesktopAction.moveUp,
                        secondary: false,
                      ),
                      onSecondaryPressed: () => _rebind(
                        context,
                        DesktopAction.moveUp,
                        secondary: true,
                      ),
                    ),
                    _BindingRow(
                      title: '向下移动',
                      primaryLabel: settings.labelOf(
                        DesktopAction.moveDown,
                        secondary: false,
                      ),
                      secondaryLabel: settings.labelOf(
                        DesktopAction.moveDown,
                        secondary: true,
                      ),
                      onPrimaryPressed: () => _rebind(
                        context,
                        DesktopAction.moveDown,
                        secondary: false,
                      ),
                      onSecondaryPressed: () => _rebind(
                        context,
                        DesktopAction.moveDown,
                        secondary: true,
                      ),
                    ),
                    _BindingRow(
                      title: '向左移动',
                      primaryLabel: settings.labelOf(
                        DesktopAction.moveLeft,
                        secondary: false,
                      ),
                      secondaryLabel: settings.labelOf(
                        DesktopAction.moveLeft,
                        secondary: true,
                      ),
                      onPrimaryPressed: () => _rebind(
                        context,
                        DesktopAction.moveLeft,
                        secondary: false,
                      ),
                      onSecondaryPressed: () => _rebind(
                        context,
                        DesktopAction.moveLeft,
                        secondary: true,
                      ),
                    ),
                    _BindingRow(
                      title: '向右移动',
                      primaryLabel: settings.labelOf(
                        DesktopAction.moveRight,
                        secondary: false,
                      ),
                      secondaryLabel: settings.labelOf(
                        DesktopAction.moveRight,
                        secondary: true,
                      ),
                      onPrimaryPressed: () => _rebind(
                        context,
                        DesktopAction.moveRight,
                        secondary: false,
                      ),
                      onSecondaryPressed: () => _rebind(
                        context,
                        DesktopAction.moveRight,
                        secondary: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      '声音设置',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    _VolumeSlider(
                      label: '总音量',
                      value: settings.masterVolume,
                      onChanged: (value) {
                        context.read<SettingsCubit>().updateVolumes(
                              masterVolume: value,
                            );
                      },
                    ),
                    _VolumeSlider(
                      label: '背景音乐',
                      value: settings.musicVolume,
                      onChanged: (value) {
                        context.read<SettingsCubit>().updateVolumes(
                              musicVolume: value,
                            );
                      },
                    ),
                    _VolumeSlider(
                      label: '音效音量',
                      value: settings.sfxVolume,
                      onChanged: (value) {
                        context.read<SettingsCubit>().updateVolumes(
                              sfxVolume: value,
                            );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _rebind(
    BuildContext context,
    DesktopAction action, {
    required bool secondary,
  }) async {
    final keyId = await showDialog<int>(
      context: context,
      builder: (_) => const _KeyCaptureDialog(),
    );

    if (keyId == null || !context.mounted) {
      return;
    }

    await context.read<SettingsCubit>().updateBinding(
          action,
          keyId,
          secondary: secondary,
        );
  }
}

class _BindingRow extends StatelessWidget {
  const _BindingRow({
    required this.title,
    required this.primaryLabel,
    required this.secondaryLabel,
    required this.onPrimaryPressed,
    required this.onSecondaryPressed,
  });

  final String title;
  final String primaryLabel;
  final String secondaryLabel;
  final VoidCallback onPrimaryPressed;
  final VoidCallback onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(title)),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: onPrimaryPressed,
              child: Text('主键: $primaryLabel'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton(
              onPressed: onSecondaryPressed,
              child: Text('副键: $secondaryLabel'),
            ),
          ),
        ],
      ),
    );
  }
}

class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 90, child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: 1,
            divisions: 20,
            label: value.toStringAsFixed(2),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _KeyCaptureDialog extends StatefulWidget {
  const _KeyCaptureDialog();

  @override
  State<_KeyCaptureDialog> createState() => _KeyCaptureDialogState();
}

class _KeyCaptureDialogState extends State<_KeyCaptureDialog> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF142033),
      title: const Text('按下新的按键'),
      content: Focus(
        autofocus: true,
        focusNode: _focusNode,
        onKeyEvent: (_, event) {
          if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
            return KeyEventResult.ignored;
          }

          if (_isModifier(event.logicalKey)) {
            return KeyEventResult.handled;
          }

          Navigator.of(context).pop(event.logicalKey.keyId);
          return KeyEventResult.handled;
        },
        child: const SizedBox(
          width: 280,
          child: Text('请直接按下你想绑定的键，按 Esc 或关闭按钮取消。'),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
      ],
    );
  }

  bool _isModifier(LogicalKeyboardKey key) {
    return key == LogicalKeyboardKey.shift ||
        key == LogicalKeyboardKey.shiftLeft ||
        key == LogicalKeyboardKey.shiftRight ||
        key == LogicalKeyboardKey.alt ||
        key == LogicalKeyboardKey.altLeft ||
        key == LogicalKeyboardKey.altRight ||
        key == LogicalKeyboardKey.control ||
        key == LogicalKeyboardKey.controlLeft ||
        key == LogicalKeyboardKey.controlRight ||
        key == LogicalKeyboardKey.meta ||
        key == LogicalKeyboardKey.metaLeft ||
        key == LogicalKeyboardKey.metaRight;
  }
}
