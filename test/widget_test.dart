import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:workplace_eq/app.dart';
import 'package:workplace_eq/models/scene.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('intro then scene list', (tester) async {
    await tester.pumpWidget(WorkplaceEqApp());
    await tester.pump();
    expect(find.textContaining('练反应，不背答案'), findsOneWidget);
    await tester.tap(find.text('去选场景'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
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
      expect(scene.frameworks, isNotEmpty);
      expect(scene.primaryFrameworkId, isNotNull);
      expect(scene.primerLens, isNotEmpty);
      expect(scene.debriefLens, isNotEmpty);
      expect(scene.assessmentAnchors, isNotEmpty);
      expect(scene.replyChips.where((c) => c.quality == ReplyChipQuality.strong),
          isNotEmpty);
      expect(scene.replyChips.any((c) => c.why.isNotEmpty), isTrue);
      expect(
        scene.landmines.every((l) => (l.frameworkViolation ?? '').isNotEmpty),
        isTrue,
      );
    }
  });
}
