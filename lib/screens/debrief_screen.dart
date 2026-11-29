import 'package:flutter/material.dart';

import '../models/assessment.dart';
import '../models/emotion.dart';
import '../widgets/radar_chart.dart';

class DebriefScreen extends StatelessWidget {
  const DebriefScreen({super.key, required this.report});

  final DebriefReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = report.processScores;

    return Scaffold(
      appBar: AppBar(
        title: const Text('复盘报告'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(report.scene.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '引擎：${report.engineMode} · 终态情绪：${report.finalEmotion.labelZh}'
            '${report.hintUsageCount > 0 ? ' · 提示×${report.hintUsageCount}' : ''}'
            '${report.scene.primaryFramework != null ? ' · ${report.scene.primaryFramework!.name}' : ''}',
            style: theme.textTheme.bodySmall,
          ),
          if (report.scene.debriefLens.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              report.scene.debriefLens,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ScoreCard(
                  title: '过程分',
                  value: p.average.round().toString(),
                  subtitle:
                      '听${p.listening.round()} 共情${p.empathy.round()} 边界${p.boundaries.round()}\n清晰${p.clarity.round()} 情绪${p.emotionalStability.round()}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScoreCard(
                  title: '结果分',
                  value: report.outcomeScore.round().toString(),
                  subtitle: report.outcomeMet ? '目标方向：达成' : '目标方向：未充分达成',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(report.outcomeNotes, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 20),
          Text('五维雷达', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Center(child: RadarChart(scores: report.radar)),
          const SizedBox(height: 20),
          Text('行动计划（一条）', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Text(report.actionPlan),
          ),
          if (report.triggeredLandmines.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('触发雷区', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(report.triggeredLandmines.join('、')),
          ],
          const SizedBox(height: 20),
          Text('逐句标注', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ...report.annotations.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('原话', style: theme.textTheme.labelLarge),
                    Text(a.originalText),
                    const SizedBox(height: 8),
                    Text('亮点：${a.strengths}'),
                    Text('风险：${a.risks}'),
                    Text('更稳妥表达：${a.saferAlternative}'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text('返回场景库'),
          ),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  final String title;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.labelLarge),
          Text(value, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(subtitle, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
