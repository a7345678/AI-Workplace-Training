import 'package:flutter/material.dart';

import '../models/scene.dart';
import 'chat_screen.dart';

/// Short primer before free-text chat: context, role, goal, framework tips.
class ScenePrimerScreen extends StatelessWidget {
  const ScenePrimerScreen({
    super.key,
    required this.scene,
    required this.hintsEnabled,
  });

  final SceneConfig scene;
  final bool hintsEnabled;

  List<String> get _tips {
    if (scene.primerLens.isNotEmpty) {
      final tips = <String>[scene.primerLens];
      for (final fw in scene.frameworks.take(2)) {
        tips.add('${fw.displayName}：${fw.summary}');
      }
      return tips;
    }
    if (scene.category == SceneCategory.upward) {
      return const [
        '本场可用「事实-影响-诉求」：先对齐对方在意的结果/口径，再摆事实与影响',
        '准备 2 个带利弊的选项，而不是只抛问题',
        '结尾用封闭问题，要一个可记录的明确答复',
      ];
    }
    return const [
      '本场可用「对事不对人 / NVC」：先对齐事实与责任边界',
      '给对方台阶：提出可执行的协作路径',
      '谈影响与截止点，避免当众施压或翻旧账',
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = scene.role;
    final primary = scene.primaryFramework;

    return Scaffold(
      appBar: AppBar(title: Text(scene.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            '${scene.category.labelZh} · ${scene.difficulty.labelZh}'
            '${primary != null ? ' · ${primary.name}' : ''}',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: '情境',
            body: scene.background,
          ),
          const SizedBox(height: 16),
          _Section(
            title: '对方是谁',
            body:
                '${role.name} · ${role.title}\n${role.personality}。沟通风格：${role.communicationStyle}',
          ),
          const SizedBox(height: 16),
          _Section(
            title: '你的沟通目标',
            body: scene.userGoal,
          ),
          const SizedBox(height: 20),
          Text('练习提示', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            '只给思路框架，不提供可照读的完整话术。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          ..._tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tip)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => ChatScreen(
                    scene: scene,
                    hintsEnabled: hintsEnabled,
                  ),
                ),
              );
            },
            child: const Text('开始练习'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(
          body,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
        ),
      ],
    );
  }
}
