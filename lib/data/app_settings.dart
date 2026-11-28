import 'package:flutter/foundation.dart';

import '../engine/role_engine_factory.dart';

/// In-memory settings for MVP (no persistence dependency required).
class AppSettings extends ChangeNotifier {
  bool hintsEnabled = true;
  bool preferLiveLlm = false;
  bool seenIntro = false;

  void setHintsEnabled(bool value) {
    hintsEnabled = value;
    notifyListeners();
  }

  void setPreferLiveLlm(bool value) {
    preferLiveLlm = value;
    notifyListeners();
  }

  void markIntroSeen() {
    seenIntro = true;
    notifyListeners();
  }

  /// True only on native builds that compiled in OPENAI_API_KEY.
  /// Always false on web — secrets are never read into the browser bundle.
  static bool get hasCompileTimeApiKey => hasCompileTimeLlmKey;
}
