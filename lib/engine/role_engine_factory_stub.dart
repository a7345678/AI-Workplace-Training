import 'mock_role_engine.dart';
import 'role_engine.dart';

RoleEngine createDefaultRoleEngine() => MockRoleEngine();

bool get hasCompileTimeLlmKey => false;
