import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../theme/tide_colors.dart';
import '../widgets/chat_bubble.dart';

/// A multi-turn chat with Gemini, streamed token-by-token (the CONVERSE pattern).
///
/// We use a [ChatSession] so the SDK keeps the conversation history for us —
/// we don't have to re-send every previous turn.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  late final ChatSession _chat = AiService.instance.startChat();

  final _controller = TextEditingController();
  final _messages = <_Msg>[];
  bool _sending = false;

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _messages.add(_Msg(text, isUser: true));
      _messages.add(const _Msg('', isUser: false)); // placeholder to stream into
      _sending = true;
      _controller.clear();
    });

    try {
      final stream = _chat.sendMessageStream(Content.text(text));
      final buffer = StringBuffer();
      await for (final chunk in stream) {
        final t = chunk.text;
        if (t == null) continue;
        buffer.write(t);
        setState(() => _messages.last = _Msg(buffer.toString(), isUser: false));
      }
      if (buffer.isEmpty) {
        setState(() => _messages.last =
            const _Msg("I couldn't answer that — try again.", isUser: false));
      }
    } catch (_) {
      setState(() => _messages.last = const _Msg(
          'The assistant is busy. Please try again.', isUser: false));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat with Gemini'),
        backgroundColor: TideColors.accent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Text('Say hello to Gemini 👋',
                        style: TextStyle(color: Colors.black45)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) => ChatBubble(
                      text: _messages[i].text.isEmpty
                          ? '…'
                          : _messages[i].text,
                      isUser: _messages[i].isUser,
                    ),
                  ),
          ),
          _Composer(
            controller: _controller,
            sending: _sending,
            onSend: _send,
          ),
        ],
      ),
    );
  }
}

class _Msg {
  const _Msg(this.text, {required this.isUser});
  final String text;
  final bool isUser;
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Message Gemini…',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: TideColors.border),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: sending ? null : onSend,
              style: IconButton.styleFrom(backgroundColor: TideColors.accent),
              icon: sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
