import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/storage/app_local_storage.dart';
import '../model/desktop_settings.dart';

class SettingsCubit extends Cubit<DesktopSettings> {
  SettingsCubit({
    required AppLocalStorage storage,
    required DesktopSettings initialSettings,
  })  : _storage = storage,
        super(initialSettings);

  final AppLocalStorage _storage;

  Future<void> updateBinding(
    DesktopAction action,
    int keyId, {
    required bool secondary,
  }) async {
    final next = switch ((action, secondary)) {
      (DesktopAction.moveUp, false) => state.copyWith(moveUpPrimaryKeyId: keyId),
      (DesktopAction.moveUp, true) => state.copyWith(moveUpSecondaryKeyId: keyId),
      (DesktopAction.moveDown, false) =>
        state.copyWith(moveDownPrimaryKeyId: keyId),
      (DesktopAction.moveDown, true) =>
        state.copyWith(moveDownSecondaryKeyId: keyId),
      (DesktopAction.moveLeft, false) =>
        state.copyWith(moveLeftPrimaryKeyId: keyId),
      (DesktopAction.moveLeft, true) =>
        state.copyWith(moveLeftSecondaryKeyId: keyId),
      (DesktopAction.moveRight, false) =>
        state.copyWith(moveRightPrimaryKeyId: keyId),
      (DesktopAction.moveRight, true) =>
        state.copyWith(moveRightSecondaryKeyId: keyId),
    };

    emit(next);
    await _storage.saveDesktopSettings(next);
  }

  Future<void> updateVolumes({
    double? masterVolume,
    double? musicVolume,
    double? sfxVolume,
  }) async {
    final next = state.copyWith(
      masterVolume: masterVolume,
      musicVolume: musicVolume,
      sfxVolume: sfxVolume,
    );

    emit(next);
    await _storage.saveDesktopSettings(next);
  }
}
