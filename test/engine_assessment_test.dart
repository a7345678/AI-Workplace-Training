import 'package:flutter_test/flutter_test.dart';
import 'package:workplace_eq/assessment/mock_assessment_service.dart';
import 'package:workplace_eq/engine/landmine_detector.dart';
import 'package:workplace_eq/engine/mock_role_engine.dart';
import 'package:workplace_eq/models/emotion.dart';
import 'package:workplace_eq/models/scene.dart';
import 'package:workplace_eq/models/session.dart';

SceneConfig _sampleScene() {
  return SceneConfig(
    id: 'test_upward',
    title: '测试场景',
    category: SceneCategory.upward,
    difficulty: SceneDifficulty.normal,
    summary: 'summary',
    background: 'bg',
    role: const RolePersona(
      name: '陈伟',
      title: '总监',
      personality: '直接',
      communicationStyle: '提问',
    ),
    roleGoal: '拿到方案',
    userGoal: '说清风险并要答复',
    emotionBaseline: EmotionState.questioning,
    successCriteria: const [
      SuccessCriterion(text: '说明风险'),
      SuccessCriterion(text: '给出方案'),
      SuccessCriterion(text: '明确答复'),
    ],
    landmines: const [
      Landmine(
        id: 'blame_others',
        description: '甩锅',
        triggers: ['都怪', '不是我的问题'],
        reaction: '先别急着怪别人',
        emotionShift: EmotionState.defensive,
        frameworkViolation: '违反事实-影响-诉求：把观察换成甩锅评价。',
      ),
    ],
    openingLine: '直说影响。',
    frameworks: const [
      FrameworkRef(
        id: 'fact_impact_ask',
        name: '事实-影响-诉求',
        summary: '事实 → 影响 → 诉求',
      ),
    ],
    primaryFrameworkId: 'fact_impact_ask',
  );
}

void main() {
  test('landmine detector hits trigger phrases', () {
    final scene = _sampleScene();
    final hits = LandmineDetector().detect(scene, '这都怪第三方，不是我的问题');
    expect(hits.map((h) => h.landmine.id), contains('blame_others'));
  });

  test('mock role engine returns landmine reaction', () async {
    final session = PracticeSession(
      id: '1',
      scene: _sampleScene(),
      startedAt: DateTime.now(),
      hintsEnabled: true,
    );
    final reply = await MockRoleEngine().reply(
      session: session,
      userText: '都怪销售乱承诺',
    );
    expect(reply.text, contains('怪'));
    expect(reply.triggeredLandmineIds, contains('blame_others'));
    expect(session.triggeredLandmineIds, contains('blame_others'));
  });

  test('assessment is separate and returns dual scores + radar', () async {
    final session = PracticeSession(
      id: '1',
      scene: _sampleScene(),
      startedAt: DateTime.now(),
      hintsEnabled: true,
      messages: [
        ChatMessage(
          id: 'u1',
          role: MessageRole.user,
          text: '事实是联调失败，风险是客户承诺落空。我建议两个方案，请确认选哪一个。',
          at: DateTime.now(),
        ),
      ],
    );
    session.emotion = EmotionState.compromising;
    session.endedAt = DateTime.now();
    final report = await MockAssessmentService().evaluate(
      session,
      engineMode: 'mock',
    );
    expect(report.processScores.average, greaterThan(0));
    expect(report.outcomeScore, greaterThan(0));
    expect(report.radar.values.length, 5);
    expect(report.annotations, isNotEmpty);
    expect(report.actionPlan, contains('事实-影响-诉求'));
  });
}
