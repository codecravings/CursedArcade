import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/constants/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/models/game_preset.dart';
import '../../data/models/game_template.dart';
import '../../data/providers/app_providers.dart';
import '../../widgets/gradient_scaffold.dart';
import 'widgets/template_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _openTemplate(BuildContext ctx, WidgetRef ref, GameTemplate t) {
    // Spawn a fresh preset and jump straight to customize.
    final preset = GamePreset.fresh(t);
    ref.read(presetsProvider.notifier).upsert(preset);
    Navigator.of(ctx).pushNamed(Routes.customize, arguments: t);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = GameTemplateCatalog.all;
    final presets = ref.watch(presetsProvider);

    return GradientScaffold(
      accent: CursedColors.chaosGradients[0],
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('cursed', style: AppTheme.display(size: 44)),
                          Text(
                            'arcade.',
                            style: AppTheme.display(
                                size: 44, color: CursedColors.lime),
                          ),
                          const Gap(6),
                          Text(
                            AppStrings.tagline,
                            style: const TextStyle(
                                color: CursedColors.textMd,
                                fontSize: 13,
                                letterSpacing: 0.4),
                          ),
                        ],
                      ).animate().fadeIn(duration: 400.ms),
                    ),
                    GestureDetector(
                      onTap: () =>
                          Navigator.of(context).pushNamed(Routes.settings),
                      child: const _CircleBtn(icon: CupertinoIcons.gear),
                    ),
                  ],
                ),
              ),
            ),
            if (presets.isNotEmpty) ...[
              const SliverToBoxAdapter(child: Gap(24)),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Row(
                    children: [
                      Text('YOUR CREATIONS',
                          style: AppTheme.display(
                              size: 14, color: CursedColors.textMd)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () =>
                            Navigator.of(context).pushNamed(Routes.presets),
                        child: const Text('see all →',
                            style: TextStyle(
                                color: CursedColors.lime,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 110,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: presets.take(8).length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) {
                      final p = presets[i];
                      final t = GameTemplateCatalog.byType(p.templateType);
                      return _PresetChip(preset: p, template: t);
                    },
                  ),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: Gap(28)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text('PICK YOUR POISON',
                        style: AppTheme.display(
                            size: 14, color: CursedColors.textMd)),
                  ],
                ),
              ),
            ),
            const SliverToBoxAdapter(child: Gap(12)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemCount: templates.length,
                itemBuilder: (_, i) => TemplateCard(
                  template: templates[i],
                  index: i,
                  onTap: () => _openTemplate(context, ref, templates[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  const _CircleBtn({required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: CursedColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: CursedColors.stroke),
      ),
      child: Icon(icon, color: CursedColors.textHi, size: 22),
    );
  }
}

class _PresetChip extends ConsumerWidget {
  final GamePreset preset;
  final GameTemplate template;
  const _PresetChip({required this.preset, required this.template});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => Navigator.of(context)
          .pushNamed(Routes.play, arguments: preset),
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: CursedColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: CursedColors.stroke),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(template.emoji, style: const TextStyle(fontSize: 28)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: CursedColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '★ ${preset.highScore}',
                    style: const TextStyle(
                        color: CursedColors.sun,
                        fontSize: 11,
                        fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              preset.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: CursedColors.textHi,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  height: 1.1),
            ),
          ],
        ),
      ),
    );
  }
}
