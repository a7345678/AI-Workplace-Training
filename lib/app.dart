import 'package:flutter/material.dart';

import 'data/app_settings.dart';
import 'data/scene_repository.dart';
import 'screens/home_shell.dart';

class WorkplaceEqApp extends StatelessWidget {
  WorkplaceEqApp({
    super.key,
    AppSettings? settings,
    SceneRepository? sceneRepository,
  })  : settings = settings ?? AppSettings(),
        sceneRepository = sceneRepository ?? SceneRepository();

  final AppSettings settings;
  final SceneRepository sceneRepository;

  static const String displayName = 'Workplace EQ';
  static const String bundleId = 'com.a7345678.workplaceeq';
  static const String privacyPolicyUrl =
      'https://example.com/workplaceeq/privacy';

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: displayName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F6B5A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: HomeShell(
        settings: settings,
        sceneRepository: sceneRepository,
      ),
    );
  }
}
