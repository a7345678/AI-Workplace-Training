import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/emotion.dart';
import '../models/session.dart';
import 'emotion_state_machine.dart';
import 'landmine_detector.dart';
import 'mock_role_engine.dart';
import 'role_engine.dart';

/// Live LLM hook for **non-web** targets only (iOS/Android/desktop).
///
/// Web / Cursor Apps builds must never import this path with a dart-define key —
/// use [createDefaultRoleEngine] from `role_engine_factory.dart` (mock on web).
///
/// Native opt-in:
/// `flutter run --dart-define=OPENAI_API_KEY=... --dart-define=OPENAI_BASE_URL=https://api.openai.com/v1 --dart-define=OPENAI_MODEL=gpt-4o-mini`
class LlmRoleEngine implements RoleEngine {
  LlmRoleEngine({
    required this.apiKey,
    this.baseUrl = 'https://api.openai.com/v1',
    this.model = 'gpt-4o-mini',
    http.Client? client,
    MockRoleEngine? fallback,
  })  : _client = client ?? http.Client(),
        _fallback = fallback ?? MockRoleEngine(),
        _detector = LandmineDetector(),
        _machine = EmotionStateMachine();

  final String apiKey;
  final String baseUrl;
  final String model;
  final http.Client _client;
  final MockRoleEngine _fallback;
  final LandmineDetector _detector;
  final EmotionStateMachine _machine;

  @override
  String get modeName => 'llm';

  static RoleEngine fromEnvironment() {
    const key = String.fromEnvironment('OPENAI_API_KEY');
    if (key.isEmpty) return MockRoleEngine();
    const base = String.fromEnvironment(
      'OPENAI_BASE_URL',
      defaultValue: 'https://api.openai.com/v1',
    );
    const model = String.fromEnvironment(
      'OPENAI_MODEL',
      defaultValue: 'gpt-4o-mini',
    );
    return LlmRoleEngine(apiKey: key, baseUrl: base, model: model);
  }

  @override
  Future<RoleReply> reply({
    required PracticeSession session,
    required String userText,
  }) async {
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

    try {
      final text = await _complete(
        session: session,
        userText: userText,
        emotion: emotion,
        landmineHint: triggered.isEmpty ? null : triggered.first.reaction,
      );
      return RoleReply(
        text: text,
        emotion: emotion,
        triggeredLandmineIds: triggered.map((e) => e.id).toList(),
        engineMode: modeName,
      );
    } catch (_) {
      final fb = await _fallback.reply(session: session, userText: userText);
      return RoleReply(
        text: fb.text,
        emotion: emotion,
        triggeredLandmineIds: triggered.map((e) => e.id).toList(),
        engineMode: 'mock-fallback',
      );
    }
  }

  Future<String> _complete({
    required PracticeSession session,
    required String userText,
    required EmotionState emotion,
    required String? landmineHint,
  }) async {
    final scene = session.scene;
    final history = session.dialogueTurns
        .map((m) => {
              'role': m.role == MessageRole.user ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();
    history.add({'role': 'user', 'content': userText});

    final system = '''
你是职场沟通模拟器中的对手角色，不是助手。
姓名：${scene.role.name}（${scene.role.title}）
性格：${scene.role.personality}
风格：${scene.role.communicationStyle}
你的目标：$scene.roleGoal
场景背景：${scene.background}
当前情绪：${emotion.name}
禁止：附和用户、给标准答案、跳出角色、剧透评分。
若触发雷区，优先按此反应表达：${landmineHint ?? '无'}
用中文回复，2–4 句，像真实职场对话。
''';

    final uri = Uri.parse('$baseUrl/chat/completions');
    final response = await _client.post(
      uri,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'model': model,
        'temperature': 0.7,
        'messages': [
          {'role': 'system', 'content': system},
          ...history,
        ],
      }),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('LLM HTTP ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = body['choices'] as List<dynamic>;
    final message = choices.first['message'] as Map<String, dynamic>;
    return (message['content'] as String).trim();
  }
}
