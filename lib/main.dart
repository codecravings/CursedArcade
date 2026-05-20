import 'package:flame/flame.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait — vertical-first UX.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Hide system overlays for max immersion; we'll re-show selectively.
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );

  // Flame device prep (texture cache warm-up happens lazily).
  await Flame.device.setPortrait();

  // Init local-first storage.
  await StorageService.init();

  runApp(const ProviderScope(child: CursedArcadeApp()));
}
