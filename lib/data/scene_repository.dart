import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/scene.dart';

class SceneRepository {
  SceneRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  List<SceneConfig>? _cache;

  Future<List<SceneConfig>> loadAll() async {
    if (_cache != null) return _cache!;
    final manifestRaw =
        await _bundle.loadString('assets/scenes/manifest.json');
    final manifest = jsonDecode(manifestRaw) as Map<String, dynamic>;
    final files = (manifest['scenes'] as List<dynamic>).cast<String>();
    final scenes = <SceneConfig>[];
    for (final file in files) {
      final raw = await _bundle.loadString('assets/scenes/$file');
      scenes.add(SceneConfig.fromJson(jsonDecode(raw) as Map<String, dynamic>));
    }
    _cache = scenes;
    return scenes;
  }

  Future<SceneConfig> byId(String id) async {
    final all = await loadAll();
    return all.firstWhere((s) => s.id == id);
  }
}
