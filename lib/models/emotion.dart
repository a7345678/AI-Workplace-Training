/// Opponent emotion states maintained by the role engine.
enum EmotionState {
  calm,
  questioning,
  defensive,
  impatient,
  compromising,
}

extension EmotionStateX on EmotionState {
  String get labelZh => switch (this) {
        EmotionState.calm => '冷静',
        EmotionState.questioning => '质疑',
        EmotionState.defensive => '防御',
        EmotionState.impatient => '不耐烦',
        EmotionState.compromising => '妥协',
      };

  static EmotionState fromWire(String value) {
    return EmotionState.values.firstWhere(
      (e) => e.name == value,
      orElse: () => EmotionState.calm,
    );
  }
}
