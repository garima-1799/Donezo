import 'package:flutter/material.dart';

import '../../../core/theme.dart';

/// Rounded-square checkbox (visual only; the parent handles the tap).
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: checked ? kGreen : kChipBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: checked
          ? const Icon(Icons.check, size: 18, color: Colors.white)
          : null,
    );
  }
}
