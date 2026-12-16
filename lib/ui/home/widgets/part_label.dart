import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../data/models/task.dart';

class PartLabel extends StatelessWidget {
  const PartLabel({super.key, required this.part});

  final DayPart part;

  @override
  Widget build(BuildContext context) {
    final (icon, text) = switch (part) {
      DayPart.morning => (Icons.wb_sunny_outlined, 'Morning'),
      DayPart.afternoon => (Icons.wb_sunny_outlined, 'Afternoon'),
      DayPart.evening => (Icons.nights_stay_outlined, 'Evening'),
    };
    return Row(
      children: [
        Icon(icon, size: 20, color: kGreen),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: kTextMuted,
          ),
        ),
      ],
    );
  }
}
