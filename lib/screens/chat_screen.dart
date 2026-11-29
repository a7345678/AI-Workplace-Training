import 'package:flutter/material.dart';

import '../assessment/mock_assessment_service.dart';
import '../engine/reply_suggestions.dart';
import '../engine/role_engine.dart';
import '../engine/role_engine_factory.dart';
import '../models/emotion.dart';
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
  final _focus = FocusNode();
  bool _busy = false;
  bool _showComposer = false;
  String _engineMode = 'mock';
  late List<String> _chips;

  @override
  void initState() {
    super.initState();
    _engine = widget.engine ?? createDefaultRoleEngine();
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
    _chips = buildReplySuggestions(_session);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _sendText(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _chips = const [];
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
      _chips = buildReplySuggestions(_session);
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
    await showFrameworkHintSheet(context, scene: widget.scene);
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.scene;
    final theme = Theme.of(context);
    final role = scene.role;
    final initial = role.name.isEmpty
        ? '?'
        : String.fromCharCode(role.name.runes.first);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Text(
                initial,
                style: TextStyle(
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(role.name, style: theme.textTheme.titleSmall),
                  Text(
                    '${role.title} · ${_session.emotion.labelZh}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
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
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                '目标：${scene.userGoal}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              itemCount: _session.messages.length + (_busy ? 1 : 0),
              itemBuilder: (context, index) {
                if (_busy && index == _session.messages.length) {
                  return _TypingRow(name: role.name, initial: initial);
                }
                final msg = _session.messages[index];
                return _MessageBubble(
                  message: msg,
                  personaName: role.name,
                  personaInitial: initial,
                );
              },
            ),
          ),
          if (!_busy && _chips.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final chip in _chips)
                      ActionChip(
                        label: Text(chip),
                        labelStyle: theme.textTheme.bodyMedium,
                        onPressed: () => _sendText(chip),
                      ),
                  ],
                ),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: _showComposer
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focus,
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            onSubmitted: _sendText,
                            decoration: const InputDecoration(
                              hintText: '自己写一句…',
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          onPressed: _busy
                              ? null
                              : () => _sendText(_controller.text),
                          icon: const Icon(Icons.send),
                        ),
                      ],
                    )
                  : Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _busy
                            ? null
                            : () {
                                setState(() => _showComposer = true);
                                WidgetsBinding.instance.addPostFrameCallback((_) {
                                  _focus.requestFocus();
                                });
                              },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('自己写一句（可选）'),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.message,
    required this.personaName,
    required this.personaInitial,
  });

  final ChatMessage message;
  final String personaName;
  final String personaInitial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mine = message.role == MessageRole.user;
    final bubble = Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.78,
      ),
      decoration: BoxDecoration(
        color: mine
            ? theme.colorScheme.primary
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(mine ? 18 : 4),
          bottomRight: Radius.circular(mine ? 4 : 18),
        ),
      ),
      child: Text(
        message.text,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: mine
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurface,
          height: 1.35,
        ),
      ),
    );

    if (mine) {
      return Align(alignment: Alignment.centerRight, child: bubble);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              personaInitial,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 2),
                  child: Text(
                    personaName,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                bubble,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingRow extends StatelessWidget {
  const _TypingRow({required this.name, required this.initial});

  final String name;
  final String initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(initial, style: const TextStyle(fontSize: 12)),
          ),
          const SizedBox(width: 8),
          Text(
            '$name 正在输入…',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
