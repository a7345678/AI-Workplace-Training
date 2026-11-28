import '../models/emotion.dart';
import '../models/scene.dart';

/// Explicit emotion transitions for the opponent role.
class EmotionStateMachine {
  EmotionState apply({
    required EmotionState current,
    required SceneDifficulty difficulty,
    required List<Landmine> triggered,
    required String userText,
    required int turnIndex,
  }) {
    var next = current;

    for (final mine in triggered) {
      if (mine.emotionShift != null) {
        next = mine.emotionShift!;
      }
    }

    final lower = userText.toLowerCase();
    final constructive = _looksConstructive(lower);
    final aggressive = _looksAggressive(lower);

    if (aggressive && next != EmotionState.impatient) {
      next = switch (next) {
        EmotionState.calm => EmotionState.questioning,
        EmotionState.questioning => EmotionState.defensive,
        EmotionState.defensive => EmotionState.impatient,
        EmotionState.compromising => EmotionState.defensive,
        EmotionState.impatient => EmotionState.impatient,
      };
    } else if (constructive) {
      next = switch (next) {
        EmotionState.impatient => EmotionState.questioning,
        EmotionState.defensive => EmotionState.questioning,
        EmotionState.questioning =>
          turnIndex >= 3 ? EmotionState.compromising : EmotionState.calm,
        EmotionState.calm =>
          turnIndex >= 4 ? EmotionState.compromising : EmotionState.calm,
        EmotionState.compromising => EmotionState.compromising,
      };
    }

    if (difficulty == SceneDifficulty.highPressure &&
        next == EmotionState.calm &&
        turnIndex < 2) {
      next = EmotionState.questioning;
    }

    return next;
  }

  bool _looksConstructive(String text) {
    const keys = [
      '方案',
      '备选',
      '风险',
      '影响',
      '建议',
      '我们可以',
      '具体',
      '日期',
      '截止',
      '事实',
      '我理解',
      '你的顾虑',
      '一起',
      '对齐',
      '确认',
    ];
    return keys.any(text.contains);
  }

  bool _looksAggressive(String text) {
    const keys = [
      '必须',
      '马上',
      '立刻',
      '否则',
      '你们不行',
      '投诉',
      '告状',
      '傻',
      '滚',
    ];
    return keys.any(text.contains);
  }
}
