import 'package:uuid/uuid.dart';

import 'asset_slot.dart';
import 'game_template.dart';

/// A user-authored, ready-to-play configuration of a template.
/// Stored as JSON in SharedPreferences (small footprint — paths only, not blobs).
class GamePreset {
  final String id;
  final GameTemplateType templateType;
  final String name;
  final Map<String, AssetSlotValue> slots;
  final int highScore;
  final DateTime createdAt;
  final DateTime updatedAt;

  const GamePreset({
    required this.id,
    required this.templateType,
    required this.name,
    required this.slots,
    required this.createdAt,
    required this.updatedAt,
    this.highScore = 0,
  });

  factory GamePreset.fresh(GameTemplate template, {String? name}) {
    final now = DateTime.now();
    return GamePreset(
      id: const Uuid().v4(),
      templateType: template.type,
      name: name ?? '${template.title} ${_randomTag()}',
      slots: {for (final s in template.slots) s.id: AssetSlotValue(slotId: s.id)},
      createdAt: now,
      updatedAt: now,
    );
  }

  GamePreset copyWith({
    String? name,
    Map<String, AssetSlotValue>? slots,
    int? highScore,
  }) =>
      GamePreset(
        id: id,
        templateType: templateType,
        name: name ?? this.name,
        slots: slots ?? this.slots,
        highScore: highScore ?? this.highScore,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );

  GamePreset withSlot(AssetSlotValue v) {
    final next = Map<String, AssetSlotValue>.from(slots);
    next[v.slotId] = v;
    return copyWith(slots: next);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'templateType': templateType.name,
        'name': name,
        'highScore': highScore,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'slots': slots.map((k, v) => MapEntry(k, v.toJson())),
      };

  factory GamePreset.fromJson(Map<String, dynamic> j) => GamePreset(
        id: j['id'] as String,
        templateType: GameTemplateType.values
            .firstWhere((e) => e.name == j['templateType']),
        name: j['name'] as String,
        highScore: (j['highScore'] as num?)?.toInt() ?? 0,
        createdAt: DateTime.parse(j['createdAt'] as String),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
        slots: (j['slots'] as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, AssetSlotValue.fromJson(v as Map<String, dynamic>)),
        ),
      );

  /// Quick % of essential slots that have been filled. Drives the "vibe meter".
  double vibeScore(GameTemplate template) {
    final essentials = template.slots.where((s) => s.essential).toList();
    if (essentials.isEmpty) return 1.0;
    final filled = essentials
        .where((s) => slots[s.id]?.isEmpty == false)
        .length;
    return filled / essentials.length;
  }
}

const _tags = ['REMIX', 'EDITION', 'V2', 'GOLD', 'DELUXE', 'CURSED', 'OG'];
int _ti = 0;
String _randomTag() => _tags[_ti++ % _tags.length];
