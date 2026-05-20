import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../data/models/game_template.dart';
import '../../data/models/game_preset.dart';
import '../../features/customize/customize_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/presets/presets_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../games/base/cursed_game_screen.dart';

class Routes {
  Routes._();
  static const home = '/';
  static const customize = '/customize';
  static const play = '/play';
  static const settings = '/settings';
  static const presets = '/presets';
}

class AppRouter {
  AppRouter._();

  static Route<dynamic>? onGenerateRoute(RouteSettings s) {
    switch (s.name) {
      case Routes.home:
        return _build(const HomeScreen());
      case Routes.customize:
        final template = s.arguments as GameTemplate;
        return _build(CustomizeScreen(template: template));
      case Routes.play:
        final preset = s.arguments as GamePreset;
        return _build(CursedGameScreen(preset: preset));
      case Routes.settings:
        return _build(const SettingsScreen());
      case Routes.presets:
        return _build(const PresetsScreen());
    }
    return null;
  }

  static Route<T> _build<T>(Widget child) {
    return CupertinoPageRoute<T>(builder: (_) => child);
  }
}
