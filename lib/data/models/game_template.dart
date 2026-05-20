import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import 'asset_slot.dart';

enum GameTemplateType { flappy, platformer, runner, match3 }

/// A template is the *definition* of a mini-game: what slots it exposes,
/// how it brands itself in the picker, what default copy lives in it.
/// The actual game logic lives in the matching [Component] under `lib/games/`.
class GameTemplate {
  final GameTemplateType type;
  final String title;
  final String tagline;
  final String emoji;
  final List<Color> gradient;
  final List<AssetSlotDef> slots;

  const GameTemplate({
    required this.type,
    required this.title,
    required this.tagline,
    required this.emoji,
    required this.gradient,
    required this.slots,
  });

  String get id => type.name;
}

/// All available templates. Add new ones HERE and they automatically appear
/// in the home picker — pure data-driven onboarding for new modes.
class GameTemplateCatalog {
  GameTemplateCatalog._();

  static final List<GameTemplate> all = [
    GameTemplate(
      type: GameTemplateType.flappy,
      title: 'FLAPPY',
      tagline: 'tap. fly. die. repeat.',
      emoji: '🐤',
      gradient: CursedColors.chaosGradients[0],
      slots: const [
        AssetSlotDef(
          id: 'player',
          label: 'The Flapper',
          hint: 'a photo of YOU works best',
          kind: AssetSlotKind.sprite,
          emoji: '🪽',
          essential: true,
        ),
        AssetSlotDef(
          id: 'obstacle',
          label: 'The Pipe',
          hint: 'anything tall and ugly',
          kind: AssetSlotKind.sprite,
          emoji: '🚧',
        ),
        AssetSlotDef(
          id: 'background',
          label: 'Vibe BG',
          hint: 'pic or screenshot',
          kind: AssetSlotKind.background,
          emoji: '🌅',
        ),
        AssetSlotDef(
          id: 'sfx_flap',
          label: 'Flap Sound',
          hint: 'short, loud, cursed',
          kind: AssetSlotKind.sound,
          emoji: '🔊',
        ),
        AssetSlotDef(
          id: 'sfx_death',
          label: 'Death Sound',
          hint: 'air horn / vine boom / scream',
          kind: AssetSlotKind.sound,
          emoji: '💀',
          essential: true,
        ),
        AssetSlotDef(
          id: 'death_text',
          label: 'Death Catchphrase',
          hint: 'what flashes when you die',
          kind: AssetSlotKind.text,
          emoji: '📝',
        ),
      ],
    ),
    GameTemplate(
      type: GameTemplateType.platformer,
      title: 'PLATFORMER',
      tagline: 'jump on blocks. don\'t touch the floor.',
      emoji: '🏃',
      gradient: CursedColors.chaosGradients[1],
      slots: const [
        AssetSlotDef(
          id: 'player', label: 'Hero', hint: 'main character',
          kind: AssetSlotKind.sprite, emoji: '🦸', essential: true,
        ),
        AssetSlotDef(
          id: 'enemy', label: 'Goon', hint: 'something to bonk',
          kind: AssetSlotKind.sprite, emoji: '👹',
        ),
        AssetSlotDef(
          id: 'background', label: 'World BG', hint: 'forest, dorm, whatever',
          kind: AssetSlotKind.background, emoji: '🌳',
        ),
        AssetSlotDef(
          id: 'sfx_jump', label: 'Jump Sound', hint: 'boing, yeet, etc',
          kind: AssetSlotKind.sound, emoji: '⬆️',
        ),
        AssetSlotDef(
          id: 'sfx_hit', label: 'Bonk Sound', hint: 'enemy stomp',
          kind: AssetSlotKind.sound, emoji: '💥',
        ),
        AssetSlotDef(
          id: 'win_text', label: 'Win Catchphrase', hint: 'flashes when you win',
          kind: AssetSlotKind.text, emoji: '🏆',
        ),
      ],
    ),
    GameTemplate(
      type: GameTemplateType.runner,
      title: 'RUNNER',
      tagline: 'auto-run. tap to jump. cope.',
      emoji: '🏎️',
      gradient: CursedColors.chaosGradients[2],
      slots: const [
        AssetSlotDef(
          id: 'player', label: 'Runner', hint: 'the one running',
          kind: AssetSlotKind.sprite, emoji: '🏃', essential: true,
        ),
        AssetSlotDef(
          id: 'obstacle', label: 'Obstacle', hint: 'thing to dodge',
          kind: AssetSlotKind.sprite, emoji: '🚧',
        ),
        AssetSlotDef(
          id: 'background', label: 'Scrolling BG', hint: 'wide image preferred',
          kind: AssetSlotKind.background, emoji: '🌆',
        ),
        AssetSlotDef(
          id: 'sfx_jump', label: 'Jump Sound', hint: 'vine boom slaps here',
          kind: AssetSlotKind.sound, emoji: '⬆️',
        ),
        AssetSlotDef(
          id: 'sfx_death', label: 'Crash Sound', hint: 'painful',
          kind: AssetSlotKind.sound, emoji: '💥', essential: true,
        ),
      ],
    ),
    GameTemplate(
      type: GameTemplateType.match3,
      title: 'MATCH-3',
      tagline: 'line up cursed faces. break brains.',
      emoji: '💎',
      gradient: CursedColors.chaosGradients[3],
      slots: const [
        AssetSlotDef(
          id: 'tile1', label: 'Tile 1', hint: 'face / icon / emoji-as-image',
          kind: AssetSlotKind.sprite, emoji: '①', essential: true,
        ),
        AssetSlotDef(
          id: 'tile2', label: 'Tile 2', hint: 'face #2',
          kind: AssetSlotKind.sprite, emoji: '②', essential: true,
        ),
        AssetSlotDef(
          id: 'tile3', label: 'Tile 3', hint: 'face #3',
          kind: AssetSlotKind.sprite, emoji: '③', essential: true,
        ),
        AssetSlotDef(
          id: 'tile4', label: 'Tile 4', hint: 'face #4',
          kind: AssetSlotKind.sprite, emoji: '④',
        ),
        AssetSlotDef(
          id: 'tile5', label: 'Tile 5', hint: 'face #5',
          kind: AssetSlotKind.sprite, emoji: '⑤',
        ),
        AssetSlotDef(
          id: 'background', label: 'Board BG', hint: 'behind the grid',
          kind: AssetSlotKind.background, emoji: '🎴',
        ),
        AssetSlotDef(
          id: 'sfx_match', label: 'Match Sound', hint: 'satisfying pop',
          kind: AssetSlotKind.sound, emoji: '✨',
        ),
      ],
    ),
  ];

  static GameTemplate byType(GameTemplateType t) =>
      all.firstWhere((e) => e.type == t);
}
