import 'package:flutter/material.dart';

import '../assessment/mock_assessment_service.dart';
import '../engine/llm_role_engine.dart';
import '../engine/role_engine.dart';
import '../models/emotion.dart'; // EmotionStateX.labelZh
import '../models/scene.dart';
import '../models/session.dart';
import '../widgets/hint_sheet.dart';
import 'debrief_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.scene,
    required this.hintsEnabled,
    this.engine,
  });

  final SceneConfig scene;
  final bool hintsEnabled;
  final RoleEngine? engine;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final RoleEngine _engine;
  late final PracticeSession _session;
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _busy = false;
  String _engineMode = 'mock';

  @override
  void initState() {
    super.initState();
    _engine = widget.engine ?? LlmRoleEngine.fromEnvironment();
    _engineMode = _engine.modeName;
    _session = PracticeSession(
      id: 's_${DateTime.now().millisecondsSinceEpoch}',
      scene: widget.scene,
      startedAt: DateTime.now(),
      hintsEnabled: widget.hintsEnabled,
      messages: [
        ChatMessage(
          id: 'open',
          role: MessageRole.opponent,
          text: widget.scene.openingLine,
          at: DateTime.now(),
          emotionAfter: widget.scene.emotionBaseline,
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _controller.clear();
      _session.messages.add(
        ChatMessage(
          id: 'u_${_session.messages.length}',
          role: MessageRole.user,
          text: text,
          at: DateTime.now(),
        ),
      );
    });
    _scrollToEnd();

    final reply = await _engine.reply(session: _session, userText: text);
    if (!mounted) return;
    setState(() {
      _session.emotion = reply.emotion;
      _engineMode = reply.engineMode;
      final userMsg = _session.messages.last;
      _session.messages[_session.messages.length - 1] = ChatMessage(
        id: userMsg.id,
        role: userMsg.role,
        text: userMsg.text,
        at: userMsg.at,
        triggeredLandmineIds: reply.triggeredLandmineIds,
      );
      _session.messages.add(
        ChatMessage(
          id: 'a_${_session.messages.length}',
          role: MessageRole.opponent,
          text: reply.text,
          at: DateTime.now(),
          triggeredLandmineIds: reply.triggeredLandmineIds,
          emotionAfter: reply.emotion,
        ),
      );
      _busy = false;
    });
    _scrollToEnd();
  }

  Future<void> _endPractice() async {
    if (_busy) return;
    final userTurns =
        _session.messages.where((m) => m.role == MessageRole.user).length;
    if (userTurns < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('至少说一轮再结束练习')),
      );
      return;
    }
    setState(() => _busy = true);
    _session.endedAt = DateTime.now();
    final report = await MockAssessmentService().evaluate(
      _session,
      engineMode: _engineMode,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => DebriefScreen(report: report),
      ),
    );
  }

  Future<void> _showHint() async {
    if (!widget.hintsEnabled) return;
    setState(() => _session.hintUsageCount += 1);
    await showFrameworkHintSheet(context);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 80,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.scene;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(scene.title),
        actions: [
          if (widget.hintsEnabled)
            IconButton(
              tooltip: '框架提示',
              onPressed: _busy ? null : _showHint,
              icon: const Icon(Icons.lightbulb_outline),
            ),
          TextButton(
            onPressed: _busy ? null : _endPractice,
            child: const Text('结束复盘'),
          ),
        ],
      ),
      body: Column(
        children: [
          Material(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${scene.role.name} · ${scene.role.title}',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '情绪：${_session.emotion.labelZh} · 引擎：$_engineMode'
                    '${_session.hintUsageCount > 0 ? ' · 提示×${_session.hintUsageCount}' : ''}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '你的目标：${scene.userGoal}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              itemCount: _session.messages.length + (_busy ? 1 : 0),
              itemBuilder: (context, index) {
                if (_busy && index == _session.messages.length) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('对方正在回应…'),
                    ),
                  );
                }
                final msg = _session.messages[index];
                final mine = msg.role == MessageRole.user;
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.82,
                    ),
                    decoration: BoxDecoration(
                      color: mine
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(msg.text),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: '输入你的回应…',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _busy ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
