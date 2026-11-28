import 'mock_role_engine.dart';
import 'role_engine.dart';

/// Web / Cursor Apps publish path: mock only — never embed API keys in the bundle.
RoleEngine createDefaultRoleEngine() => MockRoleEngine();

/// Always false on web; do not read dart-define secrets in browser builds.
bool get hasCompileTimeLlmKey => false;
