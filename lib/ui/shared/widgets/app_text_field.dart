import 'package:flutter/material.dart';

import '../../../core/theme.dart';

/// Grey filled text field with the app's rounded style.
/// The character counter is hidden: draw your own (see LabeledFieldCard).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.hint,
    required this.onChanged,
    this.maxLength,
    this.minLines = 1,
    this.maxLines = 1,
    this.fontSize = 18,
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final int? maxLength;
  final int minLines;
  final int maxLines;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      maxLength: maxLength,
      minLines: minLines,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      style: TextStyle(fontSize: fontSize),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: fontSize, color: const Color(0xFF9AA09A)),
        counterText: '',
        filled: true,
        fillColor: kChipBg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
