import '../models/scene.dart';

class LandmineHit {
  const LandmineHit(this.landmine);
  final Landmine landmine;
}

class LandmineDetector {
  List<LandmineHit> detect(SceneConfig scene, String userText) {
    final normalized = userText.toLowerCase();
    final hits = <LandmineHit>[];
    for (final mine in scene.landmines) {
      for (final trigger in mine.triggers) {
        if (normalized.contains(trigger.toLowerCase())) {
          hits.add(LandmineHit(mine));
          break;
        }
      }
    }
    return hits;
  }
}
