import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/providers/app_providers.dart';
import '../../data/services/asset_service.dart';
import '../../data/services/share_service.dart';
import '../../widgets/gradient_scaffold.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final ctrl = ref.read(settingsProvider.notifier);

    return GradientScaffold(
      appBar: AppBar(
        title: Text('settings', style: AppTheme.display(size: 22)),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          _Section(title: 'AUDIO', children: [
            _SwitchTile(
              icon: CupertinoIcons.speaker_2_fill,
              label: 'Sound effects',
              value: s.sfx,
              onChanged: ctrl.setSfx,
            ),
          ]),
          const Gap(16),
          _Section(title: 'FEEL', children: [
            _SwitchTile(
              icon: CupertinoIcons.waveform,
              label: 'Haptics',
              value: s.haptics,
              onChanged: ctrl.setHaptics,
            ),
            const Divider(color: CursedColors.stroke, height: 1),
            _SliderTile(
              icon: CupertinoIcons.bolt_fill,
              label: 'Chaos level',
              value: s.chaos,
              onChanged: ctrl.setChaos,
              hint: s.chaos < 0.1
                  ? 'sleepy'
                  : s.chaos < 0.4
                      ? 'mild'
                      : s.chaos < 0.7
                          ? 'spicy'
                          : 'unhinged',
            ),
          ]),
          const Gap(16),
          _Section(title: 'STORAGE', children: [
            _ActionTile(
              icon: CupertinoIcons.delete,
              label: 'Clear cached assets',
              hint: 'frees space — your presets stay',
              destructive: true,
              onTap: () async {
                final n = await AssetService.instance.clearCache();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('cleared $n files')),
                );
              },
            ),
          ]),
          const Gap(16),
          _Section(title: 'SOCIAL', children: [
            _ActionTile(
              icon: CupertinoIcons.share,
              label: 'Tell a friend',
              hint: 'send them down the rabbit hole',
              onTap: () => ShareService.instance.shareText(
                '${AppStrings.appName} — make your own meme games. 💀\n'
                'i made one called: [insert flex here]',
              ),
            ),
          ]),
          const Gap(32),
          Center(
            child: Text(
              'cursed arcade • v0.1\nmade with chaos',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: CursedColors.textLo,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 0, 8),
          child: Text(
            title,
            style: const TextStyle(
              color: CursedColors.textLo,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              fontSize: 11,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: CursedColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: CursedColors.stroke),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: CursedColors.lime, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    color: CursedColors.textHi,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeColor: CursedColors.hotPink,
          ),
        ],
      ),
    );
  }
}

class _SliderTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final String hint;
  const _SliderTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.hint,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: CursedColors.sun, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        color: CursedColors.textHi,
                        fontWeight: FontWeight.w700,
                        fontSize: 15)),
              ),
              Text(hint,
                  style: const TextStyle(
                      color: CursedColors.sun, fontWeight: FontWeight.w800)),
            ],
          ),
          Slider(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String hint;
  final VoidCallback onTap;
  final bool destructive;
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.destructive = false,
  });
  @override
  Widget build(BuildContext context) {
    final color = destructive ? CursedColors.danger : CursedColors.cyan;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          color: destructive ? color : CursedColors.textHi,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                  Text(hint,
                      style: const TextStyle(
                          color: CursedColors.textLo, fontSize: 12)),
                ],
              ),
            ),
            const Icon(CupertinoIcons.chevron_right,
                color: CursedColors.textLo, size: 16),
          ],
        ),
      ),
    );
  }
}
