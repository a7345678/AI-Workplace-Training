import 'package:flutter/material.dart';

import '../data/app_settings.dart';
import '../data/scene_repository.dart';
import 'intro_screen.dart';
import 'scene_list_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.settings,
    required this.sceneRepository,
  });

  final AppSettings settings;
  final SceneRepository sceneRepository;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        if (!widget.settings.seenIntro) {
          return IntroScreen(
            onContinue: widget.settings.markIntroSeen,
          );
        }

        final pages = [
          SceneListScreen(
            repository: widget.sceneRepository,
            hintsEnabled: widget.settings.hintsEnabled,
          ),
          SettingsScreen(settings: widget.settings),
        ];
        return Scaffold(
          body: IndexedStack(index: _index, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (v) => setState(() => _index = v),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.school_outlined),
                selectedIcon: Icon(Icons.school),
                label: '场景',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: '设置',
              ),
            ],
          ),
        );
      },
    );
  }
}
