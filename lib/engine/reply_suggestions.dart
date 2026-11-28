import '../models/emotion.dart';
import '../models/scene.dart';
import '../models/session.dart';

/// Builds 2–3 tap-to-send replies for the current turn (framework-ish, not scripts).
List<String> buildReplySuggestions(PracticeSession session) {
  final scene = session.scene;
  final turn =
      session.messages.where((m) => m.role == MessageRole.user).length;
  final emotion = session.emotion;

  if (turn == 0) {
    return _opening(scene);
  }
  if (emotion == EmotionState.impatient || emotion == EmotionState.defensive) {
    return _deescalate(scene);
  }
  if (turn >= 2) {
    return _closing(scene);
  }
  return _mid(scene);
}

List<String> _opening(SceneConfig scene) {
  if (scene.category == SceneCategory.upward) {
    return const [
      '我想先对齐事实和影响，再请你拍板一个方向。',
      '我理解你关心结果和对外口径，我准备了两个选项。',
      '先说清楚风险点，再一起定下一步。',
    ];
  }
  return const [
    '我想先对齐现状和责任边界，再谈怎么推进。',
    '理解你这边也有压力，我们把影响和时间点说清楚。',
    '我希望一起找到可执行的协作方式，而不是互相推。',
  ];
}

List<String> _mid(SceneConfig scene) {
  if (scene.category == SceneCategory.upward) {
    return [
      '方案 A：完整做对但延后；方案 B：按期降级交付。你更倾向哪个？',
      '核心风险是：若现在不定，对外承诺会继续落空。',
      '我需要你确认：对外口径和截止日期，谁来拍板？',
    ];
  }
  return [
    '我们能不能先确认：剩余工作和可联调日期分别是什么？',
    '如果再延期，建议同步给共同上级，避免两边空转。',
    '我可以配合调整范围，但需要一个可写进纪要的时间点。',
  ];
}

List<String> _deescalate(SceneConfig scene) {
  return [
    '我理解你着急，我不是在对抗，是想把可执行路径说清楚。',
    '我们先对事实：当前阻塞是什么，我这边能立刻做什么。',
    '给我一个可承诺的时间点或选项，我按这个推进。',
  ];
}

List<String> _closing(SceneConfig scene) {
  if (scene.category == SceneCategory.upward) {
    return [
      '请确认选 A 还是 B，以及我明天要同步给谁。',
      '那我们是否就「改期 + 统一口径」达成一致？',
      '我复述一下共识，你看有没有需要改的。',
    ];
  }
  return [
    '请确认联调日期和若再延期找谁升级。',
    '那我们是否按这个分工和时间点推进？',
    '我写成纪要发群，你看表述是否 OK。',
  ];
}
