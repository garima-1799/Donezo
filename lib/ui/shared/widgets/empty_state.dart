import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import 'primary_button.dart';

/// Generic empty screen: illustration, title, message and one action button.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.illustration,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
    this.actionIcon,
  });

  final Widget illustration;
  final String title;
  final String message;
  final String actionLabel;
  final IconData? actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          illustration,
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: kTextMuted),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            width: 240,
            label: actionLabel,
            icon: actionIcon,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}
