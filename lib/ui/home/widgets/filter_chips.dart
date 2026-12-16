import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../data/models/task.dart';

class FilterChips extends StatelessWidget {
  const FilterChips({super.key, required this.selected, required this.onChanged});

  final Category? selected;
  final ValueChanged<Category?> onChanged;

  static const _items = [
    (Category.work, 'Work', Icons.work_outline),
    (Category.personal, 'Personal', Icons.person_outline),
    (Category.health, 'Health', Icons.favorite_border),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (cat, label, icon) in _items) ...[
            GestureDetector(
              onTap: () => onChanged(selected == cat ? null : cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(
                  color: selected == cat
                      ? const Color(0xFFCFE8CF)
                      : kChipBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: kTextDark),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: kTextDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}
