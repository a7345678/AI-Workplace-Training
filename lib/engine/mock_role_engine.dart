import '../models/emotion.dart';
import '../models/session.dart';
import 'emotion_state_machine.dart';
import 'landmine_detector.dart';
import 'role_engine.dart';

/// High-quality local role player for closed-loop demos without LLM keys.
class MockRoleEngine implements RoleEngine {
  MockRoleEngine({
    LandmineDetector? detector,
    EmotionStateMachine? machine,
  })  : _detector = detector ?? LandmineDetector(),
        _machine = machine ?? EmotionStateMachine();

  final LandmineDetector _detector;
  final EmotionStateMachine _machine;

  @override
  String get modeName => 'mock';

  @override
  Future<RoleReply> reply({
    required PracticeSession session,
    required String userText,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));

    final hits = _detector.detect(session.scene, userText);
    final triggered = hits.map((h) => h.landmine).toList();
    for (final id in triggered.map((e) => e.id)) {
      if (!session.triggeredLandmineIds.contains(id)) {
        session.triggeredLandmineIds.add(id);
      }
    }

    final userTurns =
        session.messages.where((m) => m.role == MessageRole.user).length;
    final emotion = _machine.apply(
      current: session.emotion,
      difficulty: session.scene.difficulty,
      triggered: triggered,
      userText: userText,
      turnIndex: userTurns + 1,
    );

    final text = _compose(
      session: session,
      userText: userText,
      emotion: emotion,
      landmineReactions: triggered.map((e) => e.reaction).toList(),
    );

    return RoleReply(
      text: text,
      emotion: emotion,
      triggeredLandmineIds: triggered.map((e) => e.id).toList(),
      engineMode: modeName,
    );
  }

  String _compose({
    required PracticeSession session,
    required String userText,
    required EmotionState emotion,
    required List<String> landmineReactions,
  }) {
    if (landmineReactions.isNotEmpty) {
      return landmineReactions.first;
    }

    final role = session.scene.role;
    final goalHint = session.scene.roleGoal;
    final constructive = userText.contains('方案') ||
        userText.contains('建议') ||
        userText.contains('风险') ||
        userText.contains('我理解');

    return switch (emotion) {
      EmotionState.calm =>
        '嗯，${_clip(userText)}——这点我听到了。结合我这边要「$goalHint」，你再用一两句话说清：你要我现在拍板什么？',
      EmotionState.questioning =>
        '${role.name}追问：依据是什么？影响面多大？你给我的信息还不够我做判断。',
      EmotionState.defensive =>
        '你这话我不能全盘接受。先把责任边界说清楚，别把压力单方面推过来。',
      EmotionState.impatient =>
        '别绕了。给我结论：时间、选项、你要我做什么决定。三句话内说完。',
      EmotionState.compromising => constructive
          ? '行，这个方向可以谈。你把共识点复述一遍，我们按这个推进，我需要书面确认。'
          : '我可以让一步，但你得给到可执行的细节，不然我没法承诺。',
    };
  }

  String _clip(String text) {
    final t = text.trim().replaceAll('\n', ' ');
    if (t.length <= 18) return t;
    return '${t.substring(0, 18)}…';
  }
}
