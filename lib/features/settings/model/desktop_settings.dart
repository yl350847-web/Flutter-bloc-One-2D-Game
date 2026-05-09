import 'package:flutter/services.dart';

enum DesktopAction { moveUp, moveDown, moveLeft, moveRight }

class DesktopSettings {
  const DesktopSettings({
    this.moveUpPrimaryKeyId = _w,
    this.moveUpSecondaryKeyId = _arrowUp,
    this.moveDownPrimaryKeyId = _s,
    this.moveDownSecondaryKeyId = _arrowDown,
    this.moveLeftPrimaryKeyId = _a,
    this.moveLeftSecondaryKeyId = _arrowLeft,
    this.moveRightPrimaryKeyId = _d,
    this.moveRightSecondaryKeyId = _arrowRight,
    this.masterVolume = 1,
    this.musicVolume = 0.8,
    this.sfxVolume = 0.8,
  });

  static const int _w = 0x0007001A;
  static const int _a = 0x00070004;
  static const int _s = 0x00070016;
  static const int _d = 0x00070007;
  static const int _arrowUp = 0x001000304;
  static const int _arrowDown = 0x001000301;
  static const int _arrowLeft = 0x001000302;
  static const int _arrowRight = 0x001000303;

  final int moveUpPrimaryKeyId;
  final int moveUpSecondaryKeyId;
  final int moveDownPrimaryKeyId;
  final int moveDownSecondaryKeyId;
  final int moveLeftPrimaryKeyId;
  final int moveLeftSecondaryKeyId;
  final int moveRightPrimaryKeyId;
  final int moveRightSecondaryKeyId;
  final double masterVolume;
  final double musicVolume;
  final double sfxVolume;

  DesktopSettings copyWith({
    int? moveUpPrimaryKeyId,
    int? moveUpSecondaryKeyId,
    int? moveDownPrimaryKeyId,
    int? moveDownSecondaryKeyId,
    int? moveLeftPrimaryKeyId,
    int? moveLeftSecondaryKeyId,
    int? moveRightPrimaryKeyId,
    int? moveRightSecondaryKeyId,
    double? masterVolume,
    double? musicVolume,
    double? sfxVolume,
  }) {
    return DesktopSettings(
      moveUpPrimaryKeyId: moveUpPrimaryKeyId ?? this.moveUpPrimaryKeyId,
      moveUpSecondaryKeyId:
          moveUpSecondaryKeyId ?? this.moveUpSecondaryKeyId,
      moveDownPrimaryKeyId: moveDownPrimaryKeyId ?? this.moveDownPrimaryKeyId,
      moveDownSecondaryKeyId:
          moveDownSecondaryKeyId ?? this.moveDownSecondaryKeyId,
      moveLeftPrimaryKeyId: moveLeftPrimaryKeyId ?? this.moveLeftPrimaryKeyId,
      moveLeftSecondaryKeyId:
          moveLeftSecondaryKeyId ?? this.moveLeftSecondaryKeyId,
      moveRightPrimaryKeyId:
          moveRightPrimaryKeyId ?? this.moveRightPrimaryKeyId,
      moveRightSecondaryKeyId:
          moveRightSecondaryKeyId ?? this.moveRightSecondaryKeyId,
      masterVolume: masterVolume ?? this.masterVolume,
      musicVolume: musicVolume ?? this.musicVolume,
      sfxVolume: sfxVolume ?? this.sfxVolume,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'moveUpPrimaryKeyId': moveUpPrimaryKeyId,
      'moveUpSecondaryKeyId': moveUpSecondaryKeyId,
      'moveDownPrimaryKeyId': moveDownPrimaryKeyId,
      'moveDownSecondaryKeyId': moveDownSecondaryKeyId,
      'moveLeftPrimaryKeyId': moveLeftPrimaryKeyId,
      'moveLeftSecondaryKeyId': moveLeftSecondaryKeyId,
      'moveRightPrimaryKeyId': moveRightPrimaryKeyId,
      'moveRightSecondaryKeyId': moveRightSecondaryKeyId,
      'masterVolume': masterVolume,
      'musicVolume': musicVolume,
      'sfxVolume': sfxVolume,
    };
  }

  factory DesktopSettings.fromJson(Map<String, dynamic> json) {
    return DesktopSettings(
      moveUpPrimaryKeyId: json['moveUpPrimaryKeyId'] as int? ?? _w,
      moveUpSecondaryKeyId:
          json['moveUpSecondaryKeyId'] as int? ?? _arrowUp,
      moveDownPrimaryKeyId: json['moveDownPrimaryKeyId'] as int? ?? _s,
      moveDownSecondaryKeyId:
          json['moveDownSecondaryKeyId'] as int? ?? _arrowDown,
      moveLeftPrimaryKeyId: json['moveLeftPrimaryKeyId'] as int? ?? _a,
      moveLeftSecondaryKeyId:
          json['moveLeftSecondaryKeyId'] as int? ?? _arrowLeft,
      moveRightPrimaryKeyId: json['moveRightPrimaryKeyId'] as int? ?? _d,
      moveRightSecondaryKeyId:
          json['moveRightSecondaryKeyId'] as int? ?? _arrowRight,
      masterVolume: (json['masterVolume'] as num?)?.toDouble() ?? 1,
      musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.8,
      sfxVolume: (json['sfxVolume'] as num?)?.toDouble() ?? 0.8,
    );
  }

  int primaryKeyIdOf(DesktopAction action) {
    return switch (action) {
      DesktopAction.moveUp => moveUpPrimaryKeyId,
      DesktopAction.moveDown => moveDownPrimaryKeyId,
      DesktopAction.moveLeft => moveLeftPrimaryKeyId,
      DesktopAction.moveRight => moveRightPrimaryKeyId,
    };
  }

  int secondaryKeyIdOf(DesktopAction action) {
    return switch (action) {
      DesktopAction.moveUp => moveUpSecondaryKeyId,
      DesktopAction.moveDown => moveDownSecondaryKeyId,
      DesktopAction.moveLeft => moveLeftSecondaryKeyId,
      DesktopAction.moveRight => moveRightSecondaryKeyId,
    };
  }

  String labelOf(DesktopAction action, {required bool secondary}) {
    final keyId = secondary ? secondaryKeyIdOf(action) : primaryKeyIdOf(action);
    return keyLabelFor(keyId);
  }

  static String keyLabelFor(int keyId) {
    final key = LogicalKeyboardKey.findKeyByKeyId(keyId);
    if (key == null) {
      return '未设置';
    }

    final label = key.keyLabel.trim();
    if (label.isNotEmpty) {
      return label.toUpperCase();
    }

    return switch (key.keyId) {
      _arrowUp => 'Arrow Up',
      _arrowDown => 'Arrow Down',
      _arrowLeft => 'Arrow Left',
      _arrowRight => 'Arrow Right',
      _ => key.debugName ?? 'Unknown',
    };
  }
}
