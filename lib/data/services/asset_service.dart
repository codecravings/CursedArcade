import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// Handles the file-picking side of asset injection. Importantly, we COPY
/// picked files into our app's documents directory so the path stays stable
/// across reboots (iOS sometimes invalidates picker URLs).
class AssetService {
  AssetService._();
  static final instance = AssetService._();

  final _imgPicker = ImagePicker();

  Future<String?> pickImage({bool fromCamera = false}) async {
    final x = await _imgPicker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 88,
    );
    if (x == null) return null;
    return _persist(x.path, 'png');
  }

  Future<String?> pickSound() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      withData: false,
    );
    final path = res?.files.single.path;
    if (path == null) return null;
    return _persist(path, 'audio');
  }

  /// Copy the file from the system picker into a stable app-scoped location.
  /// Returns the new persistent path.
  Future<String> _persist(String srcPath, String tag) async {
    final dir = await getApplicationSupportDirectory();
    final assetsDir = Directory('${dir.path}/cursed_assets');
    if (!assetsDir.existsSync()) assetsDir.createSync(recursive: true);
    final ext = srcPath.contains('.') ? srcPath.split('.').last : tag;
    final dst = File('${assetsDir.path}/${const Uuid().v4()}.$ext');
    await File(srcPath).copy(dst.path);
    return dst.path;
  }

  /// Wipes the entire asset cache (settings → reset).
  Future<int> clearCache() async {
    final dir = await getApplicationSupportDirectory();
    final assetsDir = Directory('${dir.path}/cursed_assets');
    if (!assetsDir.existsSync()) return 0;
    int n = 0;
    for (final e in assetsDir.listSync()) {
      try {
        e.deleteSync();
        n++;
      } catch (_) {}
    }
    return n;
  }
}
