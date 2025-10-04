import 'package:flutter/material.dart';

class AuthFooter extends StatelessWidget {
  final String text;
  final String linkText;
  final VoidCallback onPressed;

  const AuthFooter({
    super.key,
    required this.text,
    required this.linkText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: const TextStyle(color: Colors.white)),
        TextButton(
          onPressed: onPressed,
          child: Text(
            linkText,
            style: const TextStyle(color: Color.fromARGB(255, 34, 89, 174)),
          ),
        ),
      ],
    );
  }
}
