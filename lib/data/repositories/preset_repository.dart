import 'dart:convert';

import '../models/game_preset.dart';
import '../services/storage_service.dart';

/// Thin layer over StorageService — converts JSON ↔ objects + sorts.
/// We deliberately avoid an ORM at MVP — preset count is low and read-write
/// is bursty (open game, save once, exit). JSON is plenty fast here.
class PresetRepository {
  PresetRepository._();
  static final instance = PresetRepository._();

  List<GamePreset> loadAll() {
    final raw = StorageService.presetsRaw;
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return list.map(GamePreset.fromJson).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (_) {
      // Corrupt store — wipe & continue rather than crash a user's run.
      StorageService.setPresetsRaw('[]');
      return const [];
    }
  }

  Future<void> _saveAll(List<GamePreset> list) async {
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await StorageService.setPresetsRaw(encoded);
  }

  Future<void> upsert(GamePreset p) async {
    final all = loadAll();
    final idx = all.indexWhere((e) => e.id == p.id);
    if (idx >= 0) {
      all[idx] = p;
    } else {
      all.add(p);
    }
    await _saveAll(all);
  }

  Future<void> delete(String id) async {
    final all = loadAll().where((e) => e.id != id).toList();
    await _saveAll(all);
  }

  Future<GamePreset> bumpHighScore(GamePreset p, int newScore) async {
    if (newScore <= p.highScore) return p;
    final updated = p.copyWith(highScore: newScore);
    await upsert(updated);
    return updated;
  }
}
