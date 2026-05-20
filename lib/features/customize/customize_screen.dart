import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/models/game_preset.dart';
import '../../data/models/game_template.dart';
import '../../data/providers/app_providers.dart';
import '../../widgets/cursed_button.dart';
import '../../widgets/gradient_scaffold.dart';
import 'widgets/asset_slot_picker.dart';

class CustomizeScreen extends ConsumerStatefulWidget {
  final GameTemplate template;
  const CustomizeScreen({super.key, required this.template});

  @override
  ConsumerState<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends ConsumerState<CustomizeScreen> {
  late GamePreset _preset;

  @override
  void initState() {
    super.initState();
    // Grab the most recent preset for this template (just-created in HomeScreen),
    // or freshen one if it's gone (defensive).
    final latest = ref
        .read(presetsProvider)
        .where((p) => p.templateType == widget.template.type)
        .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    _preset = latest.isNotEmpty
        ? latest.first
        : GamePreset.fresh(widget.template);
  }

  void _persist() {
    ref.read(presetsProvider.notifier).upsert(_preset);
  }

  void _play() {
    _persist();
    Navigator.of(context).pushNamed(Routes.play, arguments: _preset);
  }

  @override
  Widget build(BuildContext context) {
    final vibe = _preset.vibeScore(widget.template);
    return GradientScaffold(
      accent: widget.template.gradient,
      child: SafeArea(
        child: Column(
          children: [
            _Header(template: widget.template, onClose: () => Navigator.pop(context)),
            const Gap(6),
            _VibeMeter(value: vibe),
            const Gap(14),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: widget.template.slots.length,
                separatorBuilder: (_, __) => const Gap(10),
                itemBuilder: (_, i) {
                  final def = widget.template.slots[i];
                  final val = _preset.slots[def.id] ??
                      AssetSlotValue(slotId: def.id);
                  return AssetSlotPicker(
                    def: def,
                    value: val,
                    onChanged: (v) {
                      setState(() => _preset = _preset.withSlot(v));
                      _persist();
                    },
                  ).animate().fadeIn(delay: (40 * i).ms, duration: 220.ms);
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: CursedColors.bg.withOpacity(0.85),
                border: const Border(
                  top: BorderSide(color: CursedColors.stroke),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: CursedButton(
                      label: 'SAVE',
                      icon: CupertinoIcons.bookmark_fill,
                      background: CursedColors.surfaceAlt,
                      foreground: CursedColors.textHi,
                      onTap: () {
                        _persist();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('saved 💾')),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: CursedButton(
                      label: 'PLAY NOW',
                      icon: CupertinoIcons.play_arrow_solid,
                      background: CursedColors.lime,
                      foreground: Colors.black,
                      expanded: true,
                      onTap: _play,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final GameTemplate template;
  final VoidCallback onClose;
  const _Header({required this.template, required this.onClose});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: onClose,
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(CupertinoIcons.chevron_down,
                  color: CursedColors.textHi, size: 26),
            ),
          ),
          const SizedBox(width: 4),
          Text(template.emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              template.title,
              style: AppTheme.display(size: 26),
              maxLines: 1,
              overflow: TextOverflow.fade,
            ),
          ),
        ],
      ),
    );
  }
}

class _VibeMeter extends StatelessWidget {
  final double value;
  const _VibeMeter({required this.value});

  String get _label {
    if (value >= 1.0) return 'MAXIMUM AURA 🔥';
    if (value >= 0.7) return 'getting cursed ✨';
    if (value >= 0.4) return 'mid';
    return 'add stuff or it\'ll be boring';
  }

  Color get _color {
    if (value >= 1.0) return CursedColors.lime;
    if (value >= 0.7) return CursedColors.sun;
    if (value >= 0.4) return CursedColors.cyan;
    return CursedColors.textLo;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'VIBE METER',
                style: TextStyle(
                  color: CursedColors.textMd,
                  fontSize: 11,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                _label,
                style: TextStyle(
                  color: _color,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: CursedColors.surface,
              valueColor: AlwaysStoppedAnimation(_color),
            ),
          ),
        ],
      ),
    );
  }
}
