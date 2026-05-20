import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_strings.dart';

/// Viral plumbing — every "share" funnel routes through here so we can swap
/// the implementation (e.g. add watermark, append app store link, route to
/// TikTok intent on Android later) without touching screens.
class ShareService {
  ShareService._();
  static final instance = ShareService._();

  /// Saves [pngBytes] to a temp file and pops the native share sheet.
  Future<void> shareScreenshot(Uint8List pngBytes, {String? caption}) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/cursed_${const Uuid().v4()}.png');
    await file.writeAsBytes(pngBytes);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'image/png')],
      text: caption ?? AppStrings.shareCaption,
    );
  }

  Future<void> shareText(String text) =>
      Share.share(text, subject: AppStrings.appName);
}
