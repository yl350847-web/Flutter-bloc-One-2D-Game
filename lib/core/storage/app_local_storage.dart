import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/settings/model/desktop_settings.dart';
import '../../game/models/game_snapshot.dart';

class AppLocalStorage {
  AppLocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _desktopSettingsKey = 'desktop_settings_v1';
  static const _resumeSnapshotKey = 'resume_snapshot_v1';

  DesktopSettings loadDesktopSettings() {
    final raw = _prefs.getString(_desktopSettingsKey);
    if (raw == null || raw.isEmpty) {
      return const DesktopSettings();
    }

    final json = jsonDecode(raw) as Map<String, dynamic>;
    return DesktopSettings.fromJson(json);
  }

  Future<void> saveDesktopSettings(DesktopSettings settings) {
    return _prefs.setString(_desktopSettingsKey, jsonEncode(settings.toJson()));
  }

  GameSnapshot? loadResumeSnapshot() {
    final raw = _prefs.getString(_resumeSnapshotKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    final json = jsonDecode(raw) as Map<String, dynamic>;
    return GameSnapshot.fromJson(json);
  }

  Future<void> saveResumeSnapshot(GameSnapshot snapshot) {
    return _prefs.setString(_resumeSnapshotKey, jsonEncode(snapshot.toJson()));
  }

  Future<void> clearResumeSnapshot() {
    return _prefs.remove(_resumeSnapshotKey);
  }
}
