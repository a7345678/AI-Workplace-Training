import 'emotion.dart';

enum SceneCategory {
  upward,
  peer,
}

extension SceneCategoryX on SceneCategory {
  String get labelZh => switch (this) {
        SceneCategory.upward => '向上沟通',
        SceneCategory.peer => '平级协作',
      };

  static SceneCategory fromWire(String value) {
    return switch (value) {
      'upward' => SceneCategory.upward,
      'peer' => SceneCategory.peer,
      _ => SceneCategory.peer,
    };
  }
}

enum SceneDifficulty {
  normal,
  highPressure,
}

extension SceneDifficultyX on SceneDifficulty {
  String get labelZh => switch (this) {
        SceneDifficulty.normal => '普通',
        SceneDifficulty.highPressure => '高压对抗',
      };

  static SceneDifficulty fromWire(String value) {
    return switch (value) {
      'high_pressure' || 'highPressure' => SceneDifficulty.highPressure,
      _ => SceneDifficulty.normal,
    };
  }
}

class RolePersona {
  const RolePersona({
    required this.name,
    required this.title,
    required this.personality,
    required this.communicationStyle,
  });

  final String name;
  final String title;
  final String personality;
  final String communicationStyle;

  factory RolePersona.fromJson(Map<String, dynamic> json) {
    return RolePersona(
      name: json['name'] as String,
      title: json['title'] as String,
      personality: json['personality'] as String,
      communicationStyle: json['communicationStyle'] as String,
    );
  }
}

/// Named communication framework used to ground a scene.
class FrameworkRef {
  const FrameworkRef({
    required this.id,
    required this.name,
    required this.summary,
    this.nameEn,
  });

  final String id;
  final String name;
  final String? nameEn;
  /// Why this lens fits the scene (one short sentence).
  final String summary;

  String get displayName =>
      nameEn == null || nameEn!.isEmpty ? name : '$name（$nameEn）';

  factory FrameworkRef.fromJson(Map<String, dynamic> json) {
    return FrameworkRef(
      id: json['id'] as String,
      name: json['name'] as String,
      nameEn: json['nameEn'] as String?,
      summary: json['summary'] as String,
    );
  }
}

/// Assessment hook tied to a framework: what "good" vs "weak" looks like.
class AssessmentAnchor {
  const AssessmentAnchor({
    required this.id,
    required this.label,
    required this.frameworkId,
    required this.dimension,
    required this.goodLooksLike,
    required this.weakLooksLike,
    this.positiveSignals = const [],
    this.negativeSignals = const [],
  });

  final String id;
  final String label;
  final String frameworkId;
  /// One of: listening, empathy, boundaries, clarity, emotionalStability.
  final String dimension;
  final String goodLooksLike;
  final String weakLooksLike;
  final List<String> positiveSignals;
  final List<String> negativeSignals;

  factory AssessmentAnchor.fromJson(Map<String, dynamic> json) {
    return AssessmentAnchor(
      id: json['id'] as String,
      label: json['label'] as String,
      frameworkId: json['frameworkId'] as String,
      dimension: json['dimension'] as String,
      goodLooksLike: json['goodLooksLike'] as String,
      weakLooksLike: json['weakLooksLike'] as String,
      positiveSignals:
          (json['positiveSignals'] as List<dynamic>?)?.cast<String>() ??
              const [],
      negativeSignals:
          (json['negativeSignals'] as List<dynamic>?)?.cast<String>() ??
              const [],
    );
  }
}

enum ReplyChipQuality { strong, weak }

extension ReplyChipQualityX on ReplyChipQuality {
  static ReplyChipQuality fromWire(String value) {
    return switch (value) {
      'weak' => ReplyChipQuality.weak,
      _ => ReplyChipQuality.strong,
    };
  }
}

enum ReplyChipPhase { opening, mid, deescalate, closing }

extension ReplyChipPhaseX on ReplyChipPhase {
  static ReplyChipPhase fromWire(String value) {
    return switch (value) {
      'mid' => ReplyChipPhase.mid,
      'deescalate' => ReplyChipPhase.deescalate,
      'closing' => ReplyChipPhase.closing,
      _ => ReplyChipPhase.opening,
    };
  }
}

/// Tap-to-send reply option with theory rationale.
class ReplyChip {
  const ReplyChip({
    required this.text,
    required this.phase,
    required this.quality,
    required this.frameworkId,
    required this.why,
  });

  final String text;
  final ReplyChipPhase phase;
  final ReplyChipQuality quality;
  final String frameworkId;
  /// Why this option is better or worse against the named lens.
  final String why;

  factory ReplyChip.fromJson(Map<String, dynamic> json) {
    return ReplyChip(
      text: json['text'] as String,
      phase: ReplyChipPhaseX.fromWire(json['phase'] as String? ?? 'opening'),
      quality: ReplyChipQualityX.fromWire(json['quality'] as String? ?? 'strong'),
      frameworkId: json['frameworkId'] as String? ?? '',
      why: json['why'] as String? ?? '',
    );
  }
}

class Landmine {
  const Landmine({
    required this.id,
    required this.description,
    required this.triggers,
    required this.reaction,
    this.emotionShift,
    this.frameworkViolation,
  });

  final String id;
  final String description;
  final List<String> triggers;
  final String reaction;
  final EmotionState? emotionShift;
  /// Which framework principle this landmine violates.
  final String? frameworkViolation;

  factory Landmine.fromJson(Map<String, dynamic> json) {
    final shift = json['emotionShift'] as String?;
    return Landmine(
      id: json['id'] as String,
      description: json['description'] as String,
      triggers: (json['triggers'] as List<dynamic>).cast<String>(),
      reaction: json['reaction'] as String,
      emotionShift: shift == null ? null : EmotionStateX.fromWire(shift),
      frameworkViolation: json['frameworkViolation'] as String?,
    );
  }
}

class SuccessCriterion {
  const SuccessCriterion({
    required this.text,
    this.frameworkId,
    this.anchorId,
  });

  final String text;
  final String? frameworkId;
  final String? anchorId;

  factory SuccessCriterion.fromJson(dynamic raw) {
    if (raw is String) {
      return SuccessCriterion(text: raw);
    }
    final json = raw as Map<String, dynamic>;
    return SuccessCriterion(
      text: json['text'] as String,
      frameworkId: json['frameworkId'] as String?,
      anchorId: json['anchorId'] as String?,
    );
  }
}

class SceneConfig {
  const SceneConfig({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.summary,
    required this.background,
    required this.role,
    required this.roleGoal,
    required this.userGoal,
    required this.emotionBaseline,
    required this.successCriteria,
    required this.landmines,
    required this.openingLine,
    this.tags = const [],
    this.frameworks = const [],
    this.primaryFrameworkId,
    this.primerLens = '',
    this.debriefLens = '',
    this.assessmentAnchors = const [],
    this.replyChips = const [],
  });

  final String id;
  final String title;
  final SceneCategory category;
  final SceneDifficulty difficulty;
  final String summary;
  final String background;
  final RolePersona role;
  final String roleGoal;
  final String userGoal;
  final EmotionState emotionBaseline;
  final List<SuccessCriterion> successCriteria;
  final List<Landmine> landmines;
  final String openingLine;
  final List<String> tags;
  final List<FrameworkRef> frameworks;
  final String? primaryFrameworkId;
  final String primerLens;
  final String debriefLens;
  final List<AssessmentAnchor> assessmentAnchors;
  final List<ReplyChip> replyChips;

  FrameworkRef? get primaryFramework {
    if (frameworks.isEmpty) return null;
    final id = primaryFrameworkId;
    if (id == null) return frameworks.first;
    for (final f in frameworks) {
      if (f.id == id) return f;
    }
    return frameworks.first;
  }

  List<String> get successCriteriaTexts =>
      successCriteria.map((c) => c.text).toList();

  factory SceneConfig.fromJson(Map<String, dynamic> json) {
    return SceneConfig(
      id: json['id'] as String,
      title: json['title'] as String,
      category: SceneCategoryX.fromWire(json['category'] as String),
      difficulty: SceneDifficultyX.fromWire(json['difficulty'] as String),
      summary: json['summary'] as String,
      background: json['background'] as String,
      role: RolePersona.fromJson(json['role'] as Map<String, dynamic>),
      roleGoal: json['roleGoal'] as String,
      userGoal: json['userGoal'] as String,
      emotionBaseline:
          EmotionStateX.fromWire(json['emotionBaseline'] as String),
      successCriteria: (json['successCriteria'] as List<dynamic>)
          .map(SuccessCriterion.fromJson)
          .toList(),
      landmines: (json['landmines'] as List<dynamic>)
          .map((e) => Landmine.fromJson(e as Map<String, dynamic>))
          .toList(),
      openingLine: json['openingLine'] as String,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
      frameworks: (json['frameworks'] as List<dynamic>?)
              ?.map((e) => FrameworkRef.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      primaryFrameworkId: json['primaryFrameworkId'] as String?,
      primerLens: json['primerLens'] as String? ?? '',
      debriefLens: json['debriefLens'] as String? ?? '',
      assessmentAnchors: (json['assessmentAnchors'] as List<dynamic>?)
              ?.map(
                (e) => AssessmentAnchor.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      replyChips: (json['replyChips'] as List<dynamic>?)
              ?.map((e) => ReplyChip.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
