import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/models/game_template.dart';
import '../../data/providers/app_providers.dart';
import '../../widgets/gradient_scaffold.dart';

class PresetsScreen extends ConsumerWidget {
  const PresetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presets = ref.watch(presetsProvider);
    return GradientScaffold(
      appBar: AppBar(
        title: Text('your creations', style: AppTheme.display(size: 22)),
      ),
      child: presets.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🫥', style: TextStyle(fontSize: 80)),
                    const SizedBox(height: 16),
                    Text('nothing here yet',
                        style: AppTheme.display(size: 22)),
                    const SizedBox(height: 8),
                    const Text(
                      'remix a template from home to make your first cursed game',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: CursedColors.textMd),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: presets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final p = presets[i];
                final t = GameTemplateCatalog.byType(p.templateType);
                return Dismissible(
                  key: ValueKey(p.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: CursedColors.danger,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(CupertinoIcons.trash,
                        color: Colors.white),
                  ),
                  onDismissed: (_) =>
                      ref.read(presetsProvider.notifier).delete(p.id),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context)
                        .pushNamed(Routes.play, arguments: p),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: CursedColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: CursedColors.stroke),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: t.gradient),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            alignment: Alignment.center,
                            child: Text(t.emoji,
                                style: const TextStyle(fontSize: 28)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: const TextStyle(
                                        color: CursedColors.textHi,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16)),
                                const SizedBox(height: 4),
                                Text('${t.title} • best ${p.highScore}',
                                    style: const TextStyle(
                                        color: CursedColors.textMd,
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                          const Icon(CupertinoIcons.play_arrow_solid,
                              color: CursedColors.lime),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
