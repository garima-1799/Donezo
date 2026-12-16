import 'package:flutter/material.dart';

import '../../../core/theme.dart';

/// App bar with the green check logo + title and optional right-side actions.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key, this.title = 'My Tasks', this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: kBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 20,
      title: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: kGreen, size: 30),
          const SizedBox(width: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: kTextDark,
            ),
          ),
        ],
      ),
      actions: [...actions, const SizedBox(width: 8)],
    );
  }
}
