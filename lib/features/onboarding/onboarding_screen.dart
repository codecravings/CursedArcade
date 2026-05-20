import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/providers/app_providers.dart';
import '../../widgets/cursed_button.dart';
import '../../widgets/gradient_scaffold.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _ctrl = PageController();
  int _page = 0;

  void _next() async {
    if (_page < AppStrings.onboardingSlides.length - 1) {
      _ctrl.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      await ref.read(onboardingCompletedProvider.notifier).complete();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final slides = AppStrings.onboardingSlides;
    return GradientScaffold(
      accent: CursedColors.chaosGradients[_page % CursedColors.chaosGradients.length],
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: slides.length,
                itemBuilder: (_, i) {
                  final (emoji, title, sub) = slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 110))
                            .animate(key: ValueKey('$i-emoji'))
                            .scale(
                              begin: const Offset(0.2, 0.2),
                              duration: 600.ms,
                              curve: Curves.elasticOut,
                            )
                            .shake(duration: 700.ms, hz: 2),
                        const Gap(28),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: AppTheme.display(size: 44),
                        ).animate(key: ValueKey('$i-title'))
                          .fadeIn(duration: 350.ms)
                          .moveY(begin: 30, end: 0, duration: 400.ms),
                        const Gap(16),
                        Text(
                          sub,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: CursedColors.textMd,
                            fontSize: 17,
                            height: 1.4,
                          ),
                        ).animate(key: ValueKey('$i-sub'))
                          .fadeIn(delay: 150.ms, duration: 350.ms),
                      ],
                    ),
                  );
                },
              ),
            ),
            _Dots(count: slides.length, index: _page),
            const Gap(24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: CursedButton(
                label: _page == slides.length - 1
                    ? 'LET\'S COOK 🔥'
                    : 'NEXT',
                onTap: _next,
                expanded: true,
                background: CursedColors.lime,
                foreground: Colors.black,
              ),
            ),
            const Gap(20),
            TextButton(
              onPressed: () async {
                await ref.read(onboardingCompletedProvider.notifier).complete();
                if (!mounted) return;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                );
              },
              child: const Text(
                'skip',
                style: TextStyle(color: CursedColors.textLo),
              ),
            ),
            const Gap(20),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final int index;
  const _Dots({required this.count, required this.index});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: active ? CursedColors.hotPink : CursedColors.surfaceAlt,
            borderRadius: BorderRadius.circular(5),
          ),
        );
      }),
    );
  }
}
