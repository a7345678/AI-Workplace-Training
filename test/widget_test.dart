import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:workplace_eq/app.dart';
import 'package:workplace_eq/models/scene.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('scene list loads Workplace EQ shell', (tester) async {
    await tester.pumpWidget(WorkplaceEqApp());
    // First frame + async scene load
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Workplace EQ'), findsWidgets);
    expect(find.textContaining('职场情商训练'), findsOneWidget);
  });

  test('ships 10 structured scene JSON configs', () {
    final manifest = jsonDecode(
      File('assets/scenes/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final files = (manifest['scenes'] as List<dynamic>).cast<String>();
    expect(files.length, 10);
    for (final file in files) {
      final json = jsonDecode(
        File('assets/scenes/$file').readAsStringSync(),
      ) as Map<String, dynamic>;
      final scene = SceneConfig.fromJson(json);
      expect(scene.background.isNotEmpty, true);
      expect(scene.role.name.isNotEmpty, true);
      expect(scene.roleGoal.isNotEmpty, true);
      expect(scene.userGoal.isNotEmpty, true);
      expect(scene.successCriteria, isNotEmpty);
      expect(scene.landmines, isNotEmpty);
      expect(scene.openingLine.isNotEmpty, true);
    }
  });
}
