import 'package:shared_preferences/shared_preferences.dart';

/// Single source of truth for persistent KV — keep it dumb and synchronous-ish.
/// Heavier data (presets) is JSON-encoded; user-picked binaries stay on disk
/// (we only remember their paths). This is intentionally NOT a key-per-feature
/// abstraction — we don't need a repo for every domain at MVP scale.
class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get prefs => _prefs;

  // ---- Onboarding ----
  static const _kOnboarded = 'onboarded';
  static bool get onboarded => _prefs.getBool(_kOnboarded) ?? false;
  static Future<void> setOnboarded(bool v) => _prefs.setBool(_kOnboarded, v);

  // ---- Settings ----
  static const _kSfxEnabled = 'sfx_enabled';
  static const _kHapticsEnabled = 'haptics_enabled';
  static const _kChaosLevel = 'chaos_level';

  static bool get sfxEnabled => _prefs.getBool(_kSfxEnabled) ?? true;
  static Future<void> setSfxEnabled(bool v) => _prefs.setBool(_kSfxEnabled, v);

  static bool get hapticsEnabled => _prefs.getBool(_kHapticsEnabled) ?? true;
  static Future<void> setHapticsEnabled(bool v) =>
      _prefs.setBool(_kHapticsEnabled, v);

  /// 0..1 — controls how often the ChaosManager fires.
  static double get chaosLevel => _prefs.getDouble(_kChaosLevel) ?? 0.7;
  static Future<void> setChaosLevel(double v) =>
      _prefs.setDouble(_kChaosLevel, v.clamp(0.0, 1.0));

  // ---- Generic JSON ----
  static const _kPresets = 'presets_v1';
  static String? getJsonString(String key) => _prefs.getString(key);
  static Future<void> setJsonString(String key, String v) =>
      _prefs.setString(key, v);

  static String? get presetsRaw => _prefs.getString(_kPresets);
  static Future<void> setPresetsRaw(String json) =>
      _prefs.setString(_kPresets, json);
}
