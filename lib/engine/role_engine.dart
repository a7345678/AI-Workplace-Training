import '../models/emotion.dart';
import '../models/session.dart';

class RoleReply {
  const RoleReply({
    required this.text,
    required this.emotion,
    required this.triggeredLandmineIds,
    required this.engineMode,
  });

  final String text;
  final EmotionState emotion;
  final List<String> triggeredLandmineIds;
  final String engineMode;
}

/// Dialogue module interface — assessment stays separate.
abstract class RoleEngine {
  String get modeName;

  Future<RoleReply> reply({
    required PracticeSession session,
    required String userText,
  });
}
