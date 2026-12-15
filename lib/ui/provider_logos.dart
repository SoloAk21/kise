import 'package:flutter/services.dart';

/// Ids of providers that have a logo file in assets/providers/, found once at start-up so that
/// badges can choose the logo or the monogram without a failed image load.
Map<String, String> providerLogos = const {};

Future<void> loadProviderLogos() async {
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final found = <String, String>{};
    for (final path in manifest.listAssets()) {
      if (!path.startsWith('assets/providers/')) continue;
      final file = path.split('/').last;
      final dot = file.lastIndexOf('.');
      if (dot <= 0) continue;
      final ext = file.substring(dot + 1).toLowerCase();
      if (ext == 'png' || ext == 'webp' || ext == 'jpg') found[file.substring(0, dot)] = path;
    }
    providerLogos = found;
  } catch (_) {
    // No manifest (tests): monograms only.
  }
}
