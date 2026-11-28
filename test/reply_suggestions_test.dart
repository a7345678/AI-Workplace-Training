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
        successCriteria: const ['a'],
        landmines: const [],
        openingLine: '直说。',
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
    expect(chips.length, 3);
    expect(chips.first, contains('事实'));
  });
}
