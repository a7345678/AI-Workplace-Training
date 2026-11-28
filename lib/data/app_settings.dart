import 'package:flutter/foundation.dart';

/// In-memory settings for MVP (no persistence dependency required).
class AppSettings extends ChangeNotifier {
  bool hintsEnabled = true;
  bool preferLiveLlm = false;

  void setHintsEnabled(bool value) {
    hintsEnabled = value;
    notifyListeners();
  }

  void setPreferLiveLlm(bool value) {
    preferLiveLlm = value;
    notifyListeners();
  }

  static bool get hasCompileTimeApiKey =>
      const String.fromEnvironment('OPENAI_API_KEY').isNotEmpty;
}
