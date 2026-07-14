import 'package:flutter/material.dart';
import 'package:mobile/core/constants/app_colors.dart';
import 'package:mobile/shared/widgets/custom_app_bar.dart';
import 'package:mobile/shared/widgets/dashboard_card.dart';
import 'package:mobile/shared/widgets/animated_chat_bubble.dart';
import 'package:mobile/services/ai_service.dart';
import 'package:mobile/services/voice_assistant.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final List<Map<String, dynamic>> _messages = List.from(AIService.instance.getHistory().isEmpty
      ? [
          {'isUser': false, 'text': 'Hello! I can help you review your daily health summary.'}
        ]
      : AIService.instance.getHistory());
  @override
  void initState() {
    super.initState();
    AIService.instance.init().then((_) {
      if (!mounted) return;
      setState(() {
        final h = AIService.instance.getHistory();
        if (h.isNotEmpty) _messages.clear();
        _messages.addAll(h.isNotEmpty ? h : _messages);
      });
    });
  }
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;
  bool _listening = false;
  String? _lastSentText;

  Future<String?> _send(String text) async {
    if (text.trim().isEmpty) return null;
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _messages.add({'isUser': true, 'text': text});
      _sending = true;
      _lastSentText = text;
    });
    _controller.clear();
    _scrollToEnd();
    try {
      final reply = await AIService.instance.sendMessage(text);
      setState(() => _messages.add({'isUser': false, 'text': reply}));
      return reply;
    } catch (e) {
      final err = 'Failed to get response: $e';
      setState(() => _messages.add({'isUser': false, 'text': err}));
      messenger.showSnackBar(SnackBar(
        content: Text('AI error: $e'),
        action: SnackBarAction(label: 'Retry', onPressed: () {
          if (_lastSentText != null) _send(_lastSentText!);
        }),
      ));
      return null;
    } finally {
      setState(() => _sending = false);
      _scrollToEnd();
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  void dispose() {
    try {
      VoiceAssistant.instance.stopListening();
    } catch (_) {}
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'AI Chat', subtitle: 'Ask about your wellness', actions: [IconButton(onPressed: () async {
        await AIService.instance.clearAndSave();
        if (!mounted) return;
        setState(() => _messages.clear());
      }, icon: const Icon(Icons.delete_forever))]),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            itemBuilder: (context, index) {
              final m = _messages[index];
              return Column(children: [
                AnimatedChatBubble(
                  child: _ChatBubble(isUser: m['isUser'] as bool, text: m['text'] as String),
                ),
                const SizedBox(height: 10),
              ]);
            },
            itemCount: _messages.length,
          ),
        ),
        if (_sending) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('Assistant is typing...')),
        if (_listening)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.hearing_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              const Text('Listening...'),
              const SizedBox(width: 12),
              ElevatedButton.icon(onPressed: () async {
                await VoiceAssistant.instance.stopListening();
                setState(() => _listening = false);
              }, icon: const Icon(Icons.cancel_outlined), label: const Text('Cancel'))
            ]),
          ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          color: AppColors.background,
          child: DashboardCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              Expanded(
                child: TextField(controller: _controller, decoration: const InputDecoration(hintText: 'Type your message...', border: InputBorder.none, contentPadding: EdgeInsets.zero), onSubmitted: _send),
              ),
              IconButton(
                onPressed: _listening
                    ? () async {
                        await VoiceAssistant.instance.stopListening();
                        setState(() => _listening = false);
                      }
                    : () async {
                        setState(() => _listening = true);
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          await VoiceAssistant.instance.init();
                          await VoiceAssistant.instance.startListening((recognized) async {
                            // stop listening once we have final result
                            await VoiceAssistant.instance.stopListening();
                            setState(() => _listening = false);
                            final reply = await _send(recognized);
                            if (reply != null) await VoiceAssistant.instance.speak(reply);
                          });
                        } catch (e) {
                          setState(() => _listening = false);
                          messenger.showSnackBar(SnackBar(content: Text('Voice error: $e')));
                        }
                      },
                icon: Icon(_listening ? Icons.mic_none_rounded : Icons.mic_rounded, color: AppColors.primary),
              ),
              IconButton(onPressed: _sending ? null : () => _send(_controller.text), icon: const Icon(Icons.send_rounded, color: AppColors.primary)),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.isUser, required this.text});

  final bool isUser;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(text, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: isUser ? Colors.white : AppColors.textPrimary)),
      ),
    );
  }
}

// Suggestion chips removed (unused)
