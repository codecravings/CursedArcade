import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/game_preset.dart';
import '../repositories/preset_repository.dart';
import '../services/storage_service.dart';

/// We deliberately keep providers minimal. Riverpod's job here is to make
/// settings reactive across screens. Game runtime state lives inside Flame
/// — pulling it into Riverpod would just create churn.

// ----- Onboarding -----
class OnboardingController extends Notifier<bool> {
  @override
  bool build() => StorageService.onboarded;
  Future<void> complete() async {
    await StorageService.setOnboarded(true);
    state = true;
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);

// ----- Settings -----
class SettingsState {
  final bool sfx;
  final bool haptics;
  final double chaos;
  const SettingsState({required this.sfx, required this.haptics, required this.chaos});

  SettingsState copyWith({bool? sfx, bool? haptics, double? chaos}) => SettingsState(
        sfx: sfx ?? this.sfx,
        haptics: haptics ?? this.haptics,
        chaos: chaos ?? this.chaos,
      );
}

class SettingsController extends Notifier<SettingsState> {
  @override
  SettingsState build() => SettingsState(
        sfx: StorageService.sfxEnabled,
        haptics: StorageService.hapticsEnabled,
        chaos: StorageService.chaosLevel,
      );

  Future<void> setSfx(bool v) async {
    await StorageService.setSfxEnabled(v);
    state = state.copyWith(sfx: v);
  }

  Future<void> setHaptics(bool v) async {
    await StorageService.setHapticsEnabled(v);
    state = state.copyWith(haptics: v);
  }

  Future<void> setChaos(double v) async {
    await StorageService.setChaosLevel(v);
    state = state.copyWith(chaos: v);
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);

// ----- Presets -----
class PresetsController extends Notifier<List<GamePreset>> {
  @override
  List<GamePreset> build() => PresetRepository.instance.loadAll();

  Future<void> upsert(GamePreset p) async {
    await PresetRepository.instance.upsert(p);
    state = PresetRepository.instance.loadAll();
  }

  Future<void> delete(String id) async {
    await PresetRepository.instance.delete(id);
    state = PresetRepository.instance.loadAll();
  }

  Future<void> bumpScore(GamePreset p, int s) async {
    await PresetRepository.instance.bumpHighScore(p, s);
    state = PresetRepository.instance.loadAll();
  }
}

final presetsProvider =
    NotifierProvider<PresetsController, List<GamePreset>>(PresetsController.new);
