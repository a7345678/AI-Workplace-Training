import 'package:flutter_test/flutter_test.dart';
import 'package:workplace_eq/engine/reply_suggestions.dart';
import 'package:workplace_eq/models/emotion.dart';
import 'package:workplace_eq/models/scene.dart';
import 'package:workplace_eq/models/session.dart';

void main() {
  test('opening turn offers three tap replies', () {
    final session = PracticeSession(
      id: '1',
      scene: SceneConfig(
        id: 'x',
        title: 't',
        category: SceneCategory.upward,
        difficulty: SceneDifficulty.normal,
        summary: 's',
        background: 'b',
        role: const RolePersona(
          name: '陈伟',
          title: '总监',
          personality: '直接',
          communicationStyle: '提问',
        ),
        roleGoal: 'g',
        userGoal: 'u',
        emotionBaseline: EmotionState.questioning,
        successCriteria: const [SuccessCriterion(text: 'a')],
        landmines: const [],
        openingLine: '直说。',
        replyChips: const [
          ReplyChip(
            text: '我想先对齐事实和影响，再请你拍板一个方向。',
            phase: ReplyChipPhase.opening,
            quality: ReplyChipQuality.strong,
            frameworkId: 'fact_impact_ask',
            why: '符合事实-影响-诉求开场。',
          ),
          ReplyChip(
            text: '你看怎么办？',
            phase: ReplyChipPhase.opening,
            quality: ReplyChipQuality.weak,
            frameworkId: 'fact_impact_ask',
            why: '只抛问题，偏弱。',
          ),
          ReplyChip(
            text: '我准备了两个选项请你选。',
            phase: ReplyChipPhase.opening,
            quality: ReplyChipQuality.strong,
            frameworkId: 'option_framing',
            why: '带选项上门。',
          ),
        ],
      ),
      startedAt: DateTime.now(),
      hintsEnabled: true,
      messages: [
        ChatMessage(
          id: 'o',
          role: MessageRole.opponent,
          text: '直说。',
          at: DateTime.now(),
        ),
      ],
    );
    final chips = buildReplySuggestions(session);
    expect(chips.length, greaterThanOrEqualTo(2));
    expect(chips.first, contains('事实'));
    expect(chips, isNot(contains('你看怎么办？')));

    final models = buildReplyChipModels(session);
    expect(models.any((c) => c.quality == ReplyChipQuality.weak), isTrue);
    expect(models.first.why, isNotEmpty);
  });
}
