import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChatMessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  const ChatMessageBubble({
    super.key,
    required this.text,
    required this.isUser,
    required this.timestamp,
  });

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('h:mm:ss a').format(timestamp);
    final bg = isUser ? Colors.blueAccent : const Color(0xFF1E293B);
    final align = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final icon = isUser ? Icons.person : Icons.smart_toy;

    return Column(
      crossAxisAlignment: align,
      children: [
        Row(
          mainAxisAlignment:
          isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isUser)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Icon(icon, color: Colors.tealAccent),
              ),
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.75,
                ),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment:
                    isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(
                        text,
                        style: const TextStyle(color: Colors.white),
                        softWrap: true,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        timeStr,
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (isUser)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(icon, color: Colors.tealAccent),
              ),
          ],
        ),
      ],
    );
  }
}
