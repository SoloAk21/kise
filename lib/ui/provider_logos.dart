import 'package:flutter/services.dart';

/// Ids of providers that have a logo file in assets/providers/, found once at start-up so that
/// badges can choose the logo or the monogram without a failed image load.
Map<String, String> providerLogos = const {};

/// The same logos as one-colour shapes without any background (assets/marks/, made by
/// tool/make_marks.py), for the large faint mark on a bank card.
Map<String, String> providerMarks = const {};

Future<void> loadProviderLogos() async {
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final paths = manifest.listAssets();
    providerLogos = _byId(paths, 'assets/providers/');
    providerMarks = _byId(paths, 'assets/marks/');
  } catch (_) {
    // No manifest (tests): monograms only.
  }
}

/// Picture files in [folder], by their name without the extension.
Map<String, String> _byId(List<String> paths, String folder) {
  final found = <String, String>{};
  for (final path in paths) {
    if (!path.startsWith(folder)) continue;
    final file = path.split('/').last;
    final dot = file.lastIndexOf('.');
    if (dot <= 0) continue;
    final ext = file.substring(dot + 1).toLowerCase();
    if (ext == 'png' || ext == 'webp' || ext == 'jpg') found[file.substring(0, dot)] = path;
  }
  return found;
}
