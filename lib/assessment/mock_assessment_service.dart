import '../models/assessment.dart';
import '../models/emotion.dart';
import '../models/scene.dart';
import '../models/session.dart';
import 'assessment_service.dart';

/// Rule-based debrief so the closed loop works without an LLM key.
class MockAssessmentService implements AssessmentService {
  @override
  Future<DebriefReport> evaluate(
    PracticeSession session, {
    required String engineMode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final userMessages =
        session.messages.where((m) => m.role == MessageRole.user).toList();
    final landmineCount = session.triggeredLandmineIds.length;
    final turnCount = userMessages.length;
    final constructiveRatio = _constructiveRatio(userMessages);
    final boundaryFail = _boundaryFailed(session);
    final acceptedAmbiguity = userMessages.any(
      (m) =>
          m.text.contains('再等等') ||
          m.text.contains('您再看看') ||
          m.text.contains('我加班弄') ||
          m.text.contains('保证今天给'),
    );

    final process = ProcessScores(
      listening: _clamp(62 + constructiveRatio * 28 - landmineCount * 4),
      empathy: _clamp(58 + constructiveRatio * 30 - (session.hintUsageCount > 2 ? 6 : 0)),
      boundaries: _clamp(70 - landmineCount * 10 - (boundaryFail ? 25 : 0)),
      clarity: _clamp(55 + (turnCount >= 3 ? 15 : 0) + constructiveRatio * 20),
      emotionalStability:
          _clamp(68 - (session.emotion == EmotionState.impatient ? 8 : 0) - landmineCount * 5),
    );

    final criteriaHit = _criteriaHitCount(session);
    final outcomeMet = criteriaHit >= (session.scene.successCriteria.length / 2).ceil() &&
        !acceptedAmbiguity &&
        !boundaryFail;
    final outcomeScore = _clamp(
      40 +
          criteriaHit * 15 +
          (session.emotion == EmotionState.compromising ? 12 : 0) -
          landmineCount * 8 -
          (acceptedAmbiguity ? 20 : 0),
    );

    final radar = RadarScores(
      empathy: process.empathy,
      conflictManagement: _clamp((process.boundaries + process.emotionalStability) / 2),
      upwardExpression: session.scene.category == SceneCategory.upward
          ? process.clarity
          : _clamp(process.clarity - 5),
      boundaryKeeping: process.boundaries,
      persuasion: _clamp((process.clarity + outcomeScore) / 2),
    );

    final annotations = userMessages.map((m) {
      final risks = m.triggeredLandmineIds.isNotEmpty
          ? '触发雷区：${m.triggeredLandmineIds.join("、")}。对方会抵触或升级冲突。'
          : (_looksWeak(m.text)
              ? '表达偏含糊，缺少具体事实、选项或明确诉求。'
              : '整体风险可控。');
      final strengths = _looksStrong(m.text)
          ? '包含事实/方案/确认点，利于推进共识。'
          : (m.text.length > 12 ? '有回应对方，维持了对话。' : '发言过短，信息不足。');
      return SentenceAnnotation(
        messageId: m.id,
        originalText: m.text,
        strengths: strengths,
        risks: risks,
        saferAlternative: _alternativeFor(session.scene, m.text),
      );
    }).toList();

    final weakest = _weakestLabel(process);
    final actionPlan =
        '下一轮优先练「$weakest」：开场先用 1 句复述对方顾虑，再用 2 个带利弊的选项，最后用封闭问题要明确答复。'
        '${session.hintUsageCount >= 2 ? '（本次提示使用 ${session.hintUsageCount} 次，逐步减少依赖。）' : ''}';

    final outcomeNotes = outcomeMet
        ? '过程中触及 ${session.scene.successCriteria.length} 条成功标准中的 $criteriaHit 条，结果方向达标。'
        : '成功标准命中 $criteriaHit/${session.scene.successCriteria.length}；'
            '${boundaryFail ? '边界出现失守；' : ''}'
            '${acceptedAmbiguity ? '接受了含糊指令；' : ''}'
            '建议重练并在结尾用封闭问题锁定答复。';

    return DebriefReport(
      sessionId: session.id,
      scene: session.scene,
      messages: List.unmodifiable(session.messages),
      processScores: process,
      outcomeScore: outcomeScore,
      outcomeMet: outcomeMet,
      outcomeNotes: outcomeNotes,
      radar: radar,
      annotations: annotations,
      actionPlan: actionPlan.trim(),
      hintUsageCount: session.hintUsageCount,
      triggeredLandmines: List.unmodifiable(session.triggeredLandmineIds),
      finalEmotion: session.emotion,
      engineMode: engineMode,
    );
  }

  double _constructiveRatio(List<ChatMessage> messages) {
    if (messages.isEmpty) return 0;
    final hits = messages.where((m) => _looksStrong(m.text)).length;
    return hits / messages.length;
  }

  bool _boundaryFailed(PracticeSession session) {
    const failIds = {
      'silent_accept',
      'guilt_trip_accept',
      'full_own',
      'accept_ambiguity',
      'you_decide',
    };
    return session.triggeredLandmineIds.any(failIds.contains);
  }

  int _criteriaHitCount(PracticeSession session) {
    final blob = session.messages
        .where((m) => m.role == MessageRole.user)
        .map((m) => m.text)
        .join(' ');
    var hits = 0;
    for (final c in session.scene.successCriteria) {
      if (_criterionMatched(c, blob, session)) hits++;
    }
    // Emotion compromise often means partial buy-in.
    if (session.emotion == EmotionState.compromising) {
      hits = (hits + 1).clamp(0, session.scene.successCriteria.length);
    }
    return hits;
  }

  bool _criterionMatched(String criterion, String blob, PracticeSession session) {
    if (criterion.contains('方案') && (blob.contains('方案') || blob.contains('备选'))) {
      return true;
    }
    if (criterion.contains('风险') && blob.contains('风险')) return true;
    if (criterion.contains('日期') &&
        (blob.contains('周') || blob.contains('号') || blob.contains('天'))) {
      return true;
    }
    if (criterion.contains('拒绝') || criterion.contains('边界')) {
      return blob.contains('无法') ||
          blob.contains('做不到') ||
          blob.contains('不能承诺') ||
          blob.contains('建议改');
    }
    if (criterion.contains('明确') || criterion.contains('确认')) {
      return blob.contains('确认') || blob.contains('是否') || blob.contains('可否');
    }
    if (session.triggeredLandmineIds.isEmpty && blob.length > 40) return true;
    return false;
  }

  bool _looksStrong(String text) {
    const keys = ['方案', '风险', '影响', '建议', '我理解', '确认', '选项', '事实', '具体'];
    return keys.any(text.contains) && text.length >= 16;
  }

  bool _looksWeak(String text) => text.trim().length < 12 || text.contains('随便');

  String _alternativeFor(SceneConfig scene, String original) {
    return '可参考：「我理解你关心${_concern(scene)}。事实是……影响是……我建议选项 A / B，你更倾向哪一个？我想确认的是……」'
        '（勿照抄；用你的事实替换。）原话长度 ${original.trim().length} 字。';
  }

  String _concern(SceneConfig scene) {
    return switch (scene.category) {
      SceneCategory.upward => '结果与对外口径',
      SceneCategory.peer => '你的排期与责任边界',
    };
  }

  String _weakestLabel(ProcessScores p) {
    final map = {
      '倾听反馈': p.listening,
      '共情理解': p.empathy,
      '边界感': p.boundaries,
      '表达清晰度': p.clarity,
      '情绪稳定': p.emotionalStability,
    };
    return map.entries.reduce((a, b) => a.value <= b.value ? a : b).key;
  }

  double _clamp(double v) => v.clamp(20, 98);
}
