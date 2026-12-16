import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../home/home_page.dart';
import '../profile/profile_page.dart';
import '../projects/projects_page.dart';
import '../shared/widgets/widgets.dart';
import '../notifications/notification_history_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  final _pages = const [HomePage(), ProjectsPage(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar(
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NotificationHistoryPage(),
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none,
              color: kTextDark,
            ),
          ),
        ],
      ),
      // IndexedStack keeps each tab's state when you switch tabs
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: kBg,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: kGreen),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_open),
            selectedIcon: Icon(Icons.folder_open, color: kGreen),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: kGreen),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
