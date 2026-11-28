import 'emotion.dart';
import 'scene.dart';
import 'session.dart';

/// Five radar dimensions from the product plan.
class RadarScores {
  const RadarScores({
    required this.empathy,
    required this.conflictManagement,
    required this.upwardExpression,
    required this.boundaryKeeping,
    required this.persuasion,
  });

  final double empathy;
  final double conflictManagement;
  final double upwardExpression;
  final double boundaryKeeping;
  final double persuasion;

  Map<String, double> get asMap => {
        '共情': empathy,
        '冲突管理': conflictManagement,
        '向上表达': upwardExpression,
        '边界维护': boundaryKeeping,
        '说服力': persuasion,
      };

  List<double> get values => [
        empathy,
        conflictManagement,
        upwardExpression,
        boundaryKeeping,
        persuasion,
      ];
}

class ProcessScores {
  const ProcessScores({
    required this.listening,
    required this.empathy,
    required this.boundaries,
    required this.clarity,
    required this.emotionalStability,
  });

  final double listening;
  final double empathy;
  final double boundaries;
  final double clarity;
  final double emotionalStability;

  double get average =>
      (listening + empathy + boundaries + clarity + emotionalStability) / 5;
}

class SentenceAnnotation {
  const SentenceAnnotation({
    required this.messageId,
    required this.originalText,
    required this.strengths,
    required this.risks,
    required this.saferAlternative,
  });

  final String messageId;
  final String originalText;
  final String strengths;
  final String risks;
  final String saferAlternative;
}

class DebriefReport {
  const DebriefReport({
    required this.sessionId,
    required this.scene,
    required this.messages,
    required this.processScores,
    required this.outcomeScore,
    required this.outcomeMet,
    required this.outcomeNotes,
    required this.radar,
    required this.annotations,
    required this.actionPlan,
    required this.hintUsageCount,
    required this.triggeredLandmines,
    required this.finalEmotion,
    required this.engineMode,
  });

  final String sessionId;
  final SceneConfig scene;
  final List<ChatMessage> messages;
  final ProcessScores processScores;
  final double outcomeScore;
  final bool outcomeMet;
  final String outcomeNotes;
  final RadarScores radar;
  final List<SentenceAnnotation> annotations;
  final String actionPlan;
  final int hintUsageCount;
  final List<String> triggeredLandmines;
  final EmotionState finalEmotion;
  final String engineMode;
}
