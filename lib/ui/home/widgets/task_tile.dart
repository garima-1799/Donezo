import 'package:flutter/material.dart';

import '../../../core/date_utils.dart';
import '../../../core/theme.dart';
import '../../../data/models/task.dart';
import '../../shared/widgets/widgets.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({super.key, required this.task, required this.onToggle});

  final Task task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      onTap: onToggle,
      child: Row(
        children: [
          AppCheckbox(checked: task.done),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: task.done ? kTextMuted : kTextDark,
                    decoration: task.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    task.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: kTextMuted),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 16, color: kTextMuted),
                    const SizedBox(width: 6),
                    Text(
                      formatTime(task.time),
                      style: const TextStyle(fontSize: 14, color: kTextMuted),
                    ),
                    if (task.category != null) ...[
                      const SizedBox(width: 10),
                      CategoryChip(category: task.category!),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (category) {
      Category.health => (
          'Health',
          const Color(0xFFD6EBD6),
          const Color(0xFF2B6A2F),
        ),
      Category.work => (
          'Work',
          const Color(0xFFE1E4FA),
          const Color(0xFF3F4A8A),
        ),
      Category.personal => (
          'Personal',
          const Color(0xFFEBEBEB),
          const Color(0xFF444444),
        ),
    };
    return AppPill(
      label: label,
      background: bg,
      foreground: fg,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    );
  }
}
