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
    final constructiveRatio = _constructiveRatio(userMessages, session.scene);
    final boundaryFail = _boundaryFailed(session);
    final acceptedAmbiguity = userMessages.any(
      (m) =>
          m.text.contains('再等等') ||
          m.text.contains('您再看看') ||
          m.text.contains('我加班弄') ||
          m.text.contains('保证今天给'),
    );

    final anchorBoost = _anchorHitRatio(session);
    final process = ProcessScores(
      listening: _clamp(
        62 + constructiveRatio * 28 - landmineCount * 4 + anchorBoost * 6,
      ),
      empathy: _clamp(
        58 +
            constructiveRatio * 30 -
            (session.hintUsageCount > 2 ? 6 : 0) +
            _dimensionAnchorBoost(session, 'empathy') * 8,
      ),
      boundaries: _clamp(
        70 -
            landmineCount * 10 -
            (boundaryFail ? 25 : 0) +
            _dimensionAnchorBoost(session, 'boundaries') * 10,
      ),
      clarity: _clamp(
        55 +
            (turnCount >= 3 ? 15 : 0) +
            constructiveRatio * 20 +
            _dimensionAnchorBoost(session, 'clarity') * 10,
      ),
      emotionalStability: _clamp(
        68 -
            (session.emotion == EmotionState.impatient ? 8 : 0) -
            landmineCount * 5 +
            _dimensionAnchorBoost(session, 'emotionalStability') * 6,
      ),
    );

    final criteriaHit = _criteriaHitCount(session);
    final outcomeMet = criteriaHit >=
            (session.scene.successCriteria.length / 2).ceil() &&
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
      conflictManagement:
          _clamp((process.boundaries + process.emotionalStability) / 2),
      upwardExpression: session.scene.category == SceneCategory.upward
          ? process.clarity
          : _clamp(process.clarity - 5),
      boundaryKeeping: process.boundaries,
      persuasion: _clamp((process.clarity + outcomeScore) / 2),
    );

    final landmineById = {
      for (final lm in session.scene.landmines) lm.id: lm,
    };

    final annotations = userMessages.map((m) {
      final landmineNotes = m.triggeredLandmineIds.map((id) {
        final lm = landmineById[id];
        if (lm?.frameworkViolation != null) {
          return '${lm!.description}（${lm.frameworkViolation}）';
        }
        return lm?.description ?? id;
      }).join('；');

      final risks = m.triggeredLandmineIds.isNotEmpty
          ? '触发雷区：$landmineNotes。对方会抵触或升级冲突。'
          : (_looksWeak(m.text, session.scene)
              ? '表达偏含糊，未落到本场框架的事实/选项/明确诉求。'
              : '整体风险可控。');
      final strengths = _looksStrong(m.text, session.scene)
          ? _strengthNote(session.scene, m.text)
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
    final lens = session.scene.primaryFramework;
    final lensHint = lens == null
        ? '开场先用 1 句复述对方顾虑，再用 2 个带利弊的选项，最后用封闭问题要明确答复。'
        : '按「${lens.name}」练习：${lens.summary}';
    final actionPlan =
        '下一轮优先练「$weakest」：$lensHint'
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

  double _constructiveRatio(List<ChatMessage> messages, SceneConfig scene) {
    if (messages.isEmpty) return 0;
    final hits = messages.where((m) => _looksStrong(m.text, scene)).length;
    return hits / messages.length;
  }

  double _anchorHitRatio(PracticeSession session) {
    final anchors = session.scene.assessmentAnchors;
    if (anchors.isEmpty) return 0;
    final blob = _userBlob(session);
    final hits = anchors.where((a) => _anchorPositive(a, blob)).length;
    return hits / anchors.length;
  }

  double _dimensionAnchorBoost(PracticeSession session, String dimension) {
    final anchors = session.scene.assessmentAnchors
        .where((a) => a.dimension == dimension)
        .toList();
    if (anchors.isEmpty) return 0;
    final blob = _userBlob(session);
    final hits = anchors.where((a) => _anchorPositive(a, blob)).length;
    return hits / anchors.length;
  }

  bool _anchorPositive(AssessmentAnchor a, String blob) {
    if (a.negativeSignals.any(blob.contains)) return false;
    if (a.positiveSignals.isEmpty) return false;
    return a.positiveSignals.any(blob.contains);
  }

  String _userBlob(PracticeSession session) => session.messages
      .where((m) => m.role == MessageRole.user)
      .map((m) => m.text)
      .join(' ');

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
    final blob = _userBlob(session);
    var hits = 0;
    for (final c in session.scene.successCriteria) {
      if (_criterionMatched(c, blob, session)) hits++;
    }
    if (session.emotion == EmotionState.compromising) {
      hits = (hits + 1).clamp(0, session.scene.successCriteria.length);
    }
    return hits;
  }

  bool _criterionMatched(
    SuccessCriterion criterion,
    String blob,
    PracticeSession session,
  ) {
    final anchorId = criterion.anchorId;
    if (anchorId != null) {
      for (final a in session.scene.assessmentAnchors) {
        if (a.id == anchorId) return _anchorPositive(a, blob);
      }
    }
    final text = criterion.text;
    if (text.contains('方案') && (blob.contains('方案') || blob.contains('备选'))) {
      return true;
    }
    if (text.contains('风险') && blob.contains('风险')) return true;
    if (text.contains('日期') &&
        (blob.contains('周') || blob.contains('号') || blob.contains('天'))) {
      return true;
    }
    if (text.contains('拒绝') || text.contains('边界')) {
      return blob.contains('无法') ||
          blob.contains('做不到') ||
          blob.contains('不能承诺') ||
          blob.contains('建议改') ||
          blob.contains('不能');
    }
    if (text.contains('明确') || text.contains('确认')) {
      return blob.contains('确认') || blob.contains('是否') || blob.contains('可否');
    }
    if (session.triggeredLandmineIds.isEmpty && blob.length > 40) return true;
    return false;
  }

  bool _looksStrong(String text, SceneConfig scene) {
    if (scene.assessmentAnchors.isNotEmpty) {
      final pos = scene.assessmentAnchors.expand((a) => a.positiveSignals);
      if (pos.any(text.contains) && text.length >= 16) return true;
    }
    const keys = ['方案', '风险', '影响', '建议', '我理解', '确认', '选项', '事实', '具体'];
    return keys.any(text.contains) && text.length >= 16;
  }

  bool _looksWeak(String text, SceneConfig scene) {
    if (text.trim().length < 12 || text.contains('随便')) return true;
    if (scene.assessmentAnchors.isNotEmpty) {
      final neg = scene.assessmentAnchors.expand((a) => a.negativeSignals);
      if (neg.any(text.contains)) return true;
    }
    return false;
  }

  String _strengthNote(SceneConfig scene, String text) {
    final fw = scene.primaryFramework;
    final matched = scene.assessmentAnchors
        .where((a) => a.positiveSignals.any(text.contains))
        .map((a) => a.label)
        .take(2)
        .join('、');
    if (fw != null && matched.isNotEmpty) {
      return '贴合「${fw.name}」：$matched。';
    }
    if (fw != null) {
      return '包含事实/方案/确认点，利于「${fw.name}」推进。';
    }
    return '包含事实/方案/确认点，利于推进共识。';
  }

  String _alternativeFor(SceneConfig scene, String original) {
    final fw = scene.primaryFramework;
    final template = switch (fw?.id) {
      'nvc' =>
        '可参考 NVC：「观察到……（无评价）。我需要……。请求你……（具体可答应）。」',
      'desc' =>
        '可参考 DESC：描述现状 → 表达关切 → 具体请求 → 说明后果/替代。',
      'boundary_setting' || 'assertive' =>
        '可参考边界设定：「我理解……。我的约束是……。我不能……。替代路径是……。请确认……。」',
      'raci' =>
        '可参考 RACI：列出决策点，明确谁 A / 谁 R，约定文档日并同步到群。',
      'interest_based' =>
        '可参考利益谈判：先认对方利益 → 公开双方截止/影响 → 提分割或共同升级。',
      'decision_request' =>
        '可参考决策请求：选项+后果上桌 → 答复时点 → 封闭三选一写进纪要。',
      _ =>
        '可参考事实-影响-诉求：「事实是……影响是……我建议选项 A/B，请确认……。」',
    };
    return '$template（勿照抄；用你的事实替换。）原话长度 ${original.trim().length} 字。';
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
