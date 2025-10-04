import 'package:flutter/material.dart';

class ChatHeader extends StatelessWidget {
  final String title;
  final VoidCallback onClear;

  const ChatHeader({
    required this.title,
    required this.onClear,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const  Color(0xFF001437),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: onClear,
            child: const Text("Clear Chat", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
