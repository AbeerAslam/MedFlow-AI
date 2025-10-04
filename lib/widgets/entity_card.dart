import 'package:flutter/material.dart';

class EntityCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Map<String, String> info;
  final List<Map<String, dynamic>>? tags;
  final String? notes;
  final List<Widget>? actions; // 👈 NEW
  final Widget? child;


  const EntityCard({
    required this.title,
    required this.subtitle,
    required this.info,
    this.tags,
    this.notes,
    this.actions, // 👈 NEW
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(11),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color.fromARGB(199, 3, 21, 44),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(137, 7, 64, 138).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(1, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Top Row: Title + Tags + Optional Actions
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(color: Colors.tealAccent)),
                  ],
                ),
              ),
              if (actions != null) ...actions!,
            ],
          ),

          const SizedBox(height: 10),

          /// Info entries
          Wrap(
            spacing: 20,
            runSpacing: 8,
            children: info.entries
                .map((entry) => Text.rich(
              TextSpan(
                text: "${entry.key}: ",
                style: const TextStyle(color: Colors.tealAccent),
                children: [
                  TextSpan(
                    text: entry.value,
                    style: const TextStyle(color: Colors.white,overflow: TextOverflow.fade,),
                  ),
                ],
              ),
            ))
                .toList(),
          ),

          /// Optional Notes
          if (notes != null) ...[
            const SizedBox(height: 10),
            Text("Notes: $notes", style: const TextStyle(color: Colors.grey, fontSize: 14)),
          ],

          /// Tags
          if (tags != null && tags!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: tags!.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: tag['color'].withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    tag['label'],
                    style: TextStyle(color: tag['color'], fontSize: 12),
                  ),
                );
              }).toList(),
            ),
          ],
          if (child != null) ...[
            const SizedBox(height: 10),
            child!,
          ],
        ],
      ),

    );
  }
}
