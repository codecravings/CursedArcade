/// Slots are the customizable hooks a template exposes (e.g. "player sprite",
/// "death sound", "background image", "death meme text"). Templates *declare*
/// slots; presets *fill* them.

enum AssetSlotKind { sprite, background, sound, text, textPack }

class AssetSlotDef {
  final String id;
  final String label;
  final String hint;
  final AssetSlotKind kind;
  final String emoji;

  /// Bundled default — used when the user hasn't picked anything.
  /// For images/sounds this is an asset key like `assets/images/defaults/x.png`.
  /// For text it's a fallback string. Null means "show empty placeholder".
  final String? defaultAssetKey;

  /// Marks the slot as critical for vibes. We nudge the user to fill it
  /// in the customize screen via a "vibe meter".
  final bool essential;

  const AssetSlotDef({
    required this.id,
    required this.label,
    required this.hint,
    required this.kind,
    required this.emoji,
    this.defaultAssetKey,
    this.essential = false,
  });
}

/// Value the user has chosen for a slot. Exactly ONE of [filePath], [assetKey],
/// or [text] should be set; the rest are null.
class AssetSlotValue {
  final String slotId;
  final String? filePath; // device path (user pick)
  final String? assetKey; // bundled asset key
  final String? text;     // for text/textPack slots
  final List<String>? texts; // for textPack slots

  const AssetSlotValue({
    required this.slotId,
    this.filePath,
    this.assetKey,
    this.text,
    this.texts,
  });

  bool get isUserProvided => filePath != null;
  bool get isEmpty => filePath == null && assetKey == null && text == null && texts == null;

  Map<String, dynamic> toJson() => {
        'slotId': slotId,
        if (filePath != null) 'filePath': filePath,
        if (assetKey != null) 'assetKey': assetKey,
        if (text != null) 'text': text,
        if (texts != null) 'texts': texts,
      };

  factory AssetSlotValue.fromJson(Map<String, dynamic> j) => AssetSlotValue(
        slotId: j['slotId'] as String,
        filePath: j['filePath'] as String?,
        assetKey: j['assetKey'] as String?,
        text: j['text'] as String?,
        texts: (j['texts'] as List?)?.cast<String>(),
      );

  AssetSlotValue copyWith({
    String? filePath,
    String? assetKey,
    String? text,
    List<String>? texts,
    bool clearFile = false,
  }) =>
      AssetSlotValue(
        slotId: slotId,
        filePath: clearFile ? null : (filePath ?? this.filePath),
        assetKey: assetKey ?? this.assetKey,
        text: text ?? this.text,
        texts: texts ?? this.texts,
      );
}
