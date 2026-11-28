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

class Landmine {
  const Landmine({
    required this.id,
    required this.description,
    required this.triggers,
    required this.reaction,
    this.emotionShift,
  });

  final String id;
  final String description;
  final List<String> triggers;
  final String reaction;
  final EmotionState? emotionShift;

  factory Landmine.fromJson(Map<String, dynamic> json) {
    final shift = json['emotionShift'] as String?;
    return Landmine(
      id: json['id'] as String,
      description: json['description'] as String,
      triggers: (json['triggers'] as List<dynamic>).cast<String>(),
      reaction: json['reaction'] as String,
      emotionShift: shift == null ? null : EmotionStateX.fromWire(shift),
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
  final List<String> successCriteria;
  final List<Landmine> landmines;
  final String openingLine;
  final List<String> tags;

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
      successCriteria: (json['successCriteria'] as List<dynamic>).cast<String>(),
      landmines: (json['landmines'] as List<dynamic>)
          .map((e) => Landmine.fromJson(e as Map<String, dynamic>))
          .toList(),
      openingLine: json['openingLine'] as String,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
    );
  }
}
