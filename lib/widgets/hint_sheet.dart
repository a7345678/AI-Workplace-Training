import 'package:flutter/material.dart';

import '../models/scene.dart';

Future<void> showFrameworkHintSheet(
  BuildContext context, {
  SceneConfig? scene,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      final frameworks = scene?.frameworks ?? const <FrameworkRef>[];
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('沟通框架提示', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                scene?.primerLens.isNotEmpty == true
                    ? scene!.primerLens
                    : '只提示思路，不替你组织完整话术。',
              ),
              const SizedBox(height: 16),
              if (frameworks.isNotEmpty)
                ...frameworks.map(
                  (fw) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HintBlock(
                      title: fw.displayName,
                      body: fw.summary,
                    ),
                  ),
                )
              else ...[
                const _HintBlock(
                  title: '事实 → 影响 → 诉求',
                  body:
                      '1) 客观事实（可核对）\n2) 对目标/风险的影响\n3) 你希望对方做什么决定',
                ),
                const SizedBox(height: 12),
                const _HintBlock(
                  title: '非暴力沟通（NVC）四要素',
                  body: '观察 → 感受 → 需要 → 请求\n避免评价与道德绑架；请求要具体可答应。',
                ),
                const SizedBox(height: 12),
                const _HintBlock(
                  title: 'DESC / 边界设定',
                  body:
                      'Describe → Express → Specify → Consequence\n拒绝时说清约束并给替代路径，不硬刚也不讨好。',
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}

class _HintBlock extends StatelessWidget {
  const _HintBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          Text(body, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
