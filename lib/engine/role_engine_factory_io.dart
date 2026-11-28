import 'llm_role_engine.dart';
import 'role_engine.dart';

/// Native (iOS/Android/desktop) may opt into LLM via compile-time dart-define.
/// Never use this path for Flutter web / published Cursor Apps.
RoleEngine createDefaultRoleEngine() => LlmRoleEngine.fromEnvironment();

bool get hasCompileTimeLlmKey =>
    const String.fromEnvironment('OPENAI_API_KEY').isNotEmpty;
