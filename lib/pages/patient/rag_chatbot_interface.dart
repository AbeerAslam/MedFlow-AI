import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:medflow_ai/widgets/app_scaffold.dart';
import '../../models/rag_chat_message.dart';
import '../../services/rag_chat_service.dart';
import '../../widgets/chat_widgets/chat_header.dart';
import '../../widgets/chat_widgets/chat_input_field.dart';
import '../../widgets/chat_widgets/chat_message_bubble.dart';

class RagChatbotInterface extends StatefulWidget {
  final String appointmentId;

  const RagChatbotInterface({
    required this.appointmentId,
    super.key,
  });

  @override
  State<RagChatbotInterface> createState() => _RagChatbotInterfaceState();
}

class _RagChatbotInterfaceState extends State<RagChatbotInterface> {
  final RagChatService _service = RagChatService();
  final TextEditingController _controller = TextEditingController();

  final List<RagChatMessage> _messages = [];
  bool _isTyping = false;
  List<String> _summary = [];
  bool _showSummary = true;
  final ScrollController _scrollCtrl = ScrollController();

  final List<String> _quickQuestions = [
    "Summarize my voice messages",
    "What are the key points?",
    "What symptoms were mentioned?",
    "What should I do next?",
    "Give me the main takeaways",
    "Are there any important details?"
  ];

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final msgs = await _service.fetchMessages(widget.appointmentId);
    final sum = await _service.fetchSummary(widget.appointmentId);
    setState(() {
      _messages.addAll(msgs);
      _summary = sum;
    });
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final userMsg = RagChatMessage(
      id: DateTime.now().toIso8601String(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    setState(() {
      _messages.add(userMsg);
      _isTyping = true;
    });
    _controller.clear();
    await _service.saveMessage(widget.appointmentId, userMsg);

    try {
      final reply = await _service.chatWithAI(
        appointmentId: widget.appointmentId,
        history: _messages,
        userMsg: text,
      );
      final aiMsg = RagChatMessage(
        id: DateTime.now().toIso8601String(),
        text: reply,
        isUser: false,
        timestamp: DateTime.now(),
      );
      setState(() => _messages.add(aiMsg));
      await _service.saveMessage(widget.appointmentId, aiMsg);
    } catch (e) {
      final errMsg = RagChatMessage(
        id: DateTime.now().toIso8601String(),
        text: "Sorry, something went wrong.",
        isUser: false,
        timestamp: DateTime.now(),
      );
      setState(() => _messages.add(errMsg));
      await _service.saveMessage(widget.appointmentId, errMsg);
    } finally {
      setState(() => _isTyping = false);
      _scrollToEnd();
    }
  }

  Widget _buildSummaryCard() {
    if (_summary.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.withOpacity(0.05),
                  Color.fromARGB(199, 3, 21, 44).withOpacity(0.6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1.2,
              ),
            ),
            child: Theme(
              data: ThemeData().copyWith(
                dividerColor: Colors.transparent,
                unselectedWidgetColor: Colors.white70,
              ),
              child: ExpansionTile(
                initiallyExpanded: _showSummary,
                onExpansionChanged: (val) => setState(() => _showSummary = val),
                title: Align(
                  alignment: Alignment.center,
                  child: Text(
                    "Summary of Voice Notes",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                ),
                iconColor: Colors.white,
                collapsedIconColor: Colors.white70,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: SingleChildScrollView(
                      child: Column(
                        children: _summary.map((point) {
                          return ListTile(
                            title: Text(
                              point,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16),
                          );
                        }).toList(),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(body:SafeArea(
      child:  Column(
          children: [
            // Header
            ChatHeader(
              title: "🧠 RAG Voice Assistant",
              onClear: () => setState(() => _messages.clear()),
            ),

            // Summary
            _buildSummaryCard(),

            // Chat Messages
            Expanded(
              child: ListView.builder(
                controller: _scrollCtrl,
                itemCount: _messages.length,
                itemBuilder: (_, i) => ChatMessageBubble(
                  text: _messages[i].text,
                  isUser: _messages[i].isUser,
                  timestamp: _messages[i].timestamp,
                ),
              ),
            ),
            const Divider(
              height: 1,
              thickness: 1,
              color: Colors.white12,
            ),
            // Quick Questions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _quickQuestions.map((q) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ActionChip(
                        label: Text(q, style: const TextStyle(color: Colors.white)),
                        backgroundColor: const Color(0xFF001437),
                        onPressed: () => setState(() => _controller.text = q),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const Divider(
              height: 2,
              thickness: 1,
              color: Colors.white12,
            ),
            // Input Field
            ChatInputField(
              controller: _controller,
              hintText: "Ask me anything...",
              isSending: _isTyping,
              onSend: _sendMessage,
            ),
          ],
        ),
    ),
    );
  }
}
