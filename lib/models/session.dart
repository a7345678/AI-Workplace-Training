import 'emotion.dart';
import 'scene.dart';

enum MessageRole { user, opponent, system }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.at,
    this.triggeredLandmineIds = const [],
    this.emotionAfter,
  });

  final String id;
  final MessageRole role;
  final String text;
  final DateTime at;
  final List<String> triggeredLandmineIds;
  final EmotionState? emotionAfter;
}

class PracticeSession {
  PracticeSession({
    required this.id,
    required this.scene,
    required this.startedAt,
    required this.hintsEnabled,
    List<ChatMessage>? messages,
    EmotionState? emotion,
    this.hintUsageCount = 0,
    List<String>? triggeredLandmineIds,
  })  : messages = messages ?? <ChatMessage>[],
        emotion = emotion ?? scene.emotionBaseline,
        triggeredLandmineIds = triggeredLandmineIds ?? <String>[];

  final String id;
  final SceneConfig scene;
  final DateTime startedAt;
  final bool hintsEnabled;
  final List<ChatMessage> messages;
  EmotionState emotion;
  int hintUsageCount;
  final List<String> triggeredLandmineIds;
  DateTime? endedAt;

  bool get isEnded => endedAt != null;

  List<ChatMessage> get dialogueTurns =>
      messages.where((m) => m.role != MessageRole.system).toList();
}
