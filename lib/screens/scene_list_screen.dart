import 'package:flutter/material.dart';

import '../data/scene_repository.dart';
import '../models/scene.dart';
import 'scene_primer_screen.dart';

class SceneListScreen extends StatefulWidget {
  const SceneListScreen({
    super.key,
    required this.repository,
    required this.hintsEnabled,
  });

  final SceneRepository repository;
  final bool hintsEnabled;

  @override
  State<SceneListScreen> createState() => _SceneListScreenState();
}

class _SceneListScreenState extends State<SceneListScreen> {
  late Future<List<SceneConfig>> _future;
  SceneCategory? _filter;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Workplace EQ')),
      body: FutureBuilder<List<SceneConfig>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('场景加载失败：${snapshot.error}'));
          }
          final all = snapshot.data ?? const <SceneConfig>[];
          final scenes = _filter == null
              ? all
              : all.where((s) => s.category == _filter).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                '职场情商训练',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                '低风险对话沙盒：练临场反应，不背标准答案。结束后有逐句复盘。',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('全部'),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                  FilterChip(
                    label: const Text('向上沟通'),
                    selected: _filter == SceneCategory.upward,
                    onSelected: (_) =>
                        setState(() => _filter = SceneCategory.upward),
                  ),
                  FilterChip(
                    label: const Text('平级协作'),
                    selected: _filter == SceneCategory.peer,
                    onSelected: (_) =>
                        setState(() => _filter = SceneCategory.peer),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...scenes.map((scene) => _SceneTile(
                    scene: scene,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ScenePrimerScreen(
                            scene: scene,
                            hintsEnabled: widget.hintsEnabled,
                          ),
                        ),
                      );
                    },
                  )),
            ],
          );
        },
      ),
    );
  }
}

class _SceneTile extends StatelessWidget {
  const _SceneTile({required this.scene, required this.onTap});

  final SceneConfig scene;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        title: Text(scene.title),
        subtitle: Text(
          '${scene.category.labelZh} · ${scene.difficulty.labelZh}\n${scene.summary}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
