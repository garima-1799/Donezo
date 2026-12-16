import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import 'app_card.dart';

/// Card with a label (and optional small text on the right) above a form field.
class LabeledFieldCard extends StatelessWidget {
  const LabeledFieldCard({
    super.key,
    required this.label,
    required this.child,
    this.trailingText,
    this.footer,
  });

  final String label;
  final Widget child;
  final String? trailingText; // e.g. "0/80" or "Optional"
  final Widget? footer; // e.g. a hint row under the field

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (trailingText != null)
                Text(
                  trailingText!,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: kTextMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          child,
          if (footer != null) ...[const SizedBox(height: 12), footer!],
        ],
      ),
    );
  }
}
