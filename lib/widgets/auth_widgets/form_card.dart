import 'package:flutter/material.dart';

class FormCard extends StatelessWidget {
  final Widget child;

  const FormCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 129,
      shadowColor: const Color.fromARGB(137, 24, 45, 94).withOpacity(0.3),
      color: const Color.fromARGB(255, 2, 11, 25),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: child,
      ),
    );
  }
}
